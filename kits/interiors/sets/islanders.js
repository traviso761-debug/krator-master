/* ======================== Interior set: Ring Sea Islanders (kits/islanders) ========================
   Sikau East (Sumba / Kautoa: ie-* peaked uma houses, kava halls, weavers, smithies & ip-* palace)
   and Hikau West (Rumah / Batak / Toraja: iw-* saddle-roofed pile longhouses, assembly hall & workshops),
   furnished from the 17 bespoke Islander catalog pieces + Islander common/court/trade/works tiers.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const POOR = 0.26, MID = 0.56, RICH = 0.86, CIVIC = 0.78;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.islander) IX.CULTURE_FAMILY.islander = ['shore-kin', 'reedlake', 'hykkousoi', 'generic', 'scrap'];

  const L = [];
  const add = function (it) { it.culture = it.culture || 'islander'; L.push(it); return it; };

  const islBody = (id, w, d, n, program, o) => {
    o = o || {};
    const cx = o.cx || 0, cz = o.cz || 0, sh = o.sh || 2.9;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 1.6 : o.G,
      levels: Array.from({ length: n }, () => ({ h: sh })), wall: o.wall || 0.22, roof: o.roof || 'gable',
      doors: o.doors || [{ at: [cx + (o.doorX || 0), cz + d / 2], w: o.doorW || 1.15 }],
      program: program
    };
  };

  /* ---------------- 1. SIKAU EAST: SUMBA / KAUTOA HOUSES, WORKSHOPS & PALACE (ie-*, ip-*) */
  add({ key: 'ie-hut-scrap', name: 'Scrap Hut (Kautoa)', wealth: POOR, types: SF, lot: [8.2, 7.4],
    bodies: [islBody('hut', 5.8, 5.2, 1, ['isl_uma_house'], { G: 0.7, sh: 2.7, doorW: 0.95 })],
    note: 'stilt garden-edge hut patched with salvage iron, pandan mat bed, hearth stones, heirloom chest and kava gourds' });
  add({ key: 'ie-hut-garden', name: 'Garden Hut (Kautoa)', wealth: POOR, types: SF, lot: [7.6, 8.0],
    bodies: [islBody('hut', 6.0, 5.4, 1, ['isl_uma_house'], { G: 1.4, sh: 2.8, doorW: 1.0 })],
    note: 'small peaked Kautoan stilt hut with woven bamboo walls and ancestral hearth-rack' });
  add({ key: 'ie-house-shared', name: 'Shared House (Kautoa)', wealth: POOR, types: MF, units: 2, lot: [12.0, 9.0],
    bodies: [
      islBody('west_unit', 5.4, 5.6, 1, ['isl_uma_house'], { cx: -2.8, G: 1.2, sh: 2.85 }),
      islBody('east_unit', 5.4, 5.6, 1, ['isl_uma_house'], { cx: 2.8, G: 1.2, sh: 2.85 })
    ],
    note: 'two-family Sikau stilt house under a shared thatched tower skirt' });
  add({ key: 'ie-house-uma', name: 'Peaked Uma Family House (Kautoa)', wealth: MID, types: SF, lot: [12.4, 13.4],
    bodies: [islBody('uma', 7.4, 6.8, 1, ['isl_uma_house'], { G: 1.6, sh: 3.1 })],
    note: 'classic Kautoan Sumba uma on piles with four-post marapu hearth-rack, pandan sleeping platform and mamuli chest' });
  add({ key: 'ie-house-twin', name: 'Twin-Peaked House (Kautoa)', wealth: MID, types: MF, units: 2, lot: [18.0, 13.0],
    bodies: [
      islBody('west_uma', 6.2, 6.4, 1, ['isl_uma_house'], { cx: -3.2, G: 1.6, sh: 3.1 }),
      islBody('east_uma', 6.2, 6.4, 1, ['isl_uma_house'], { cx: 3.2, G: 1.6, sh: 3.1 })
    ],
    note: 'extended-kin twin-tower Kautoan longhouse sharing a front veranda' });
  add({ key: 'ie-house-clan', name: 'Clan Uma House (Kautoa)', wealth: MID, types: MF, units: 2, lot: [15.0, 16.0],
    bodies: [islBody('clan_uma', 9.2, 8.6, 1, ['isl_rumah_longhouse', 'bedroom', 'bedroom'], { G: 1.8, sh: 3.3, doorW: 1.35 })],
    note: 'broad Sikau clan house with hinggi ikat loom, kava tanoa bowl, pandan screens and twin sleeping chambers' });
  add({ key: 'ie-house-long', name: 'Long House (Kautoa)', wealth: MID, types: MF, units: 2, lot: [19.0, 15.0],
    bodies: [islBody('long_uma', 11.4, 6.4, 1, ['isl_rumah_longhouse', 'bedroom', 'bedroom'], { G: 1.6, sh: 3.2 })],
    note: 'extended-family Sikau longhouse under a horned saddle-and-spire roof' });
  add({ key: 'ie-house-cross', name: 'Cross-Roofed House (Kautoa)', wealth: MID, types: SF, lot: [15.0, 17.0],
    bodies: [islBody('cross_uma', 7.8, 7.4, 1, ['isl_uma_house'], { G: 1.7, sh: 3.25 })],
    note: 'cross-gabled Kautoan family house with clam-shell standing lamp and star-chart table' });
  add({ key: 'ie-house-wealthy', name: 'Wealthy Uma (Kautoa)', wealth: RICH, types: SF, lot: [16.0, 17.0],
    bodies: [islBody('wealthy_uma', 9.2, 8.6, 1, ['isl_rumah_longhouse', 'bedroom'], { G: 2.0, sh: 3.4, doorW: 1.4 })],
    note: 'prosperous Sikau house with woven diamond tower facade, buffalo-horn chief stool and nacre shell-money table' });
  add({ key: 'ie-house-great', name: 'Great Ancestral Uma (Kautoa)', wealth: RICH, types: MF.concat(['religious']), units: 2, lot: [19.0, 20.0],
    bodies: [islBody('great_uma', 10.8, 10.2, 1, ['isl_chief_hall', 'isl_uma_house', 'isl_uma_house'], { G: 2.0, sh: 3.6, doorW: 1.5 })],
    note: 'noble clan ancestral uma housing marapu shrine-cabinet, buffalo-horn throne, mamuli chests and hearth-rack' });
  add({ key: 'ie-house-noble', name: 'Noble Walled Compound (Kautoa)', wealth: RICH, types: SF, lot: [30.0, 27.0],
    bodies: [islBody('noble_uma', 8.8, 8.0, 1, ['isl_rumah_longhouse', 'bedroom'], { cz: -2.0, G: 1.9, sh: 3.4, doorW: 1.4 })],
    note: 'coral-walled noble compound house flanked by raised tribute granaries and megalith tombs' });
  add({ key: 'ie-house-chief', name: 'Village Chief\'s House (Kautoa)', wealth: RICH, types: SF.concat(['civic']), lot: [25.0, 24.0],
    bodies: [islBody('chief_uma', 12.2, 8.4, 1, ['isl_chief_hall', 'isl_uma_house'], { G: 2.8, sh: 3.6, doorW: 1.5 })],
    note: 'elevated chief\'s residence and council hall with buffalo-horn stool, shell-money counting desk and kava tanoa' });
  add({ key: 'ie-hall', name: 'Village Council Hall (Kautoa)', wealth: CIVIC, types: ['civic'], residence: false, lot: [28.0, 22.0],
    bodies: [islBody('council_hall', 16.0, 10.4, 1, ['isl_chief_hall', 'isl_kava_hall'], { G: 2.2, sh: 3.8, doorW: 1.8 })],
    note: 'Sikau assembly and kava-circle hall with shell-money counting table, ancestor shrine and paddle-spear racks' });
  add({ key: 'ie-kava-house', name: 'Kava Drinking House (Kautoa)', wealth: MID, types: ['tavern'], residence: false, lot: [15.0, 14.0],
    bodies: [islBody('kava_room', 9.2, 7.6, 1, ['isl_kava_hall'], { G: 1.4, sh: 3.2, doorW: 1.4 })],
    note: 'ceremonial and social kava house furnished with four-legged tanoa bowls, bamboo hibiscus-strainer stands and mats' });
  add({ key: 'ie-weaver', name: 'Hinggi Ikat & Tapa Weaver\'s Loft (Kautoa)', wealth: MID, types: ['industry', 'market/shop'], residence: false, lot: [14.0, 13.0],
    bodies: [islBody('weaver_loft', 8.6, 7.2, 1, ['isl_weaver_loft'], { G: 1.2, sh: 3.1, doorW: 1.3 })],
    note: 'Sikau ikat dyers\' and barkcloth beaters\' workshop with vertical hinggi warp-looms and carved tapa anvil-benches' });
  add({ key: 'ie-trader', name: 'Pearl & Shell-Money Factor\'s Shop (Kautoa)', wealth: RICH, types: ['market/shop'], residence: false, lot: [14.0, 13.0],
    bodies: [islBody('trader_shop', 8.8, 7.4, 1, ['isl_weaver_loft', 'shop'], { G: 1.2, sh: 3.2, doorW: 1.35 })],
    note: 'lagoon pearl-sorter and shell-money merchant house with graded brass sieves and nacre fathom tables' });
  add({ key: 'ie-smithy', name: 'Valapo Charcoal-Bellows Smithy (East)', wealth: MID, types: ['industry'], residence: false, lot: [14.0, 13.0],
    bodies: [islBody('smithy_shed', 8.2, 6.8, 1, ['isl_valapo_smithy'], { G: 0.35, sh: 3.2, doorW: 1.4 })],
    note: 'open-sided bloomery smithy powered by twin vertical giant-bamboo Valapo piston bellows' });
  add({ key: 'ie-warehouse', name: 'Salted-Reef & Copra Godown (Kautoa)', wealth: MID, types: ['industry', 'market/shop'], residence: false, lot: [16.0, 13.0],
    bodies: [islBody('godown', 10.6, 7.6, 1, ['store'], { G: 1.0, sh: 3.3, doorW: 1.5 })],
    note: 'raised harbour storehouse with bamboo salted-reef drying racks, mamuli chests and copra bins' });
  add({ key: 'ip-hall', name: 'Great Royal Audience Hall of Kautoa', wealth: RICH, types: ['civic'], residence: false, lot: [36.0, 37.0],
    bodies: [islBody('royal_hall', 20.0, 14.0, 1, ['isl_chief_hall', 'isl_kava_hall'], { cz: -2.5, G: 2.8, sh: 4.4, doorW: 2.2 })],
    note: 'sixteen-ribbed royal audience hall of the Raja of Kautoa with buffalo-horn throne, royal shell-money mint table and ancestor shrines' });
  add({ key: 'ip-pavilion', name: 'Royal Council Pavilion (Kautoa Palace)', wealth: RICH, types: ['civic'], residence: false, lot: [16.0, 14.0],
    bodies: [islBody('council_pav', 10.4, 8.2, 1, ['isl_chief_hall'], { G: 1.8, sh: 3.6, doorW: 1.6 })],
    note: 'stepped palace council pavilion with drua star-chart tables and giant clam-shell oil lamps' });
  add({ key: 'ip-residence', name: 'Royal Inner-Court Residence (Kautoa Palace)', wealth: RICH, types: SF, lot: [22.0, 18.0],
    bodies: [islBody('royal_uma', 13.6, 9.6, 1, ['isl_chief_hall', 'isl_uma_house', 'bedroom'], { G: 2.2, sh: 3.6, doorW: 1.6 })],
    note: 'three-spired royal residence with pandan sleeping platforms, pandan chevron screens and nacre-inlaid heirlooms' });

  /* ---------------- 2. HIKAU WEST: RUMAH, BATAK & TONGKONAN LONGHOUSES & WORKSHOPS (iw-*) */
  add({ key: 'iw-hut-scrap', name: 'Scrap Hut (West)', wealth: POOR, types: SF, lot: [7.6, 6.6],
    bodies: [islBody('hut', 5.8, 5.0, 1, ['isl_uma_house'], { G: 0.9, sh: 2.7, doorW: 0.95 })],
    note: 'salvage-mended Hikau stilt hut with horned tin roof, pandan sleeping platform and hearth' });
  add({ key: 'iw-hut-fisher', name: 'Fisher\'s Stilt Hut (West)', wealth: POOR, types: SF, lot: [8.4, 7.0],
    bodies: [islBody('fisher_hut', 6.0, 5.2, 1, ['isl_uma_house'], { G: 1.7, sh: 2.8, doorW: 0.95 })],
    note: 'tall bamboo-stilt Hikau fisher hut with salted-reef drying rack and coir paddle-spear rack' });
  add({ key: 'iw-house-shared', name: 'Shared Longhut (West)', wealth: POOR, types: MF, units: 2, lot: [12.2, 7.4],
    bodies: [
      islBody('west_bay', 5.2, 5.2, 1, ['isl_uma_house'], { cx: -2.7, G: 1.3, sh: 2.8 }),
      islBody('east_bay', 5.2, 5.2, 1, ['isl_uma_house'], { cx: 2.7, G: 1.3, sh: 2.8 })
    ],
    note: 'two-family Hikau longhut on tarred piles' });
  add({ key: 'iw-house-rumah', name: 'Rumah Saddle-Roof House (West)', wealth: MID, types: SF, lot: [16.6, 12.6],
    bodies: [islBody('rumah', 9.8, 5.8, 1, ['isl_uma_house', 'bedroom'], { G: 1.7, sh: 3.1, doorW: 1.1 })],
    note: 'classic Hikau rumah on piles under twin gonjong roof horns with pandan screens and hinggi loom' });
  add({ key: 'iw-house-batak', name: 'Batak Clan House (West)', wealth: MID, types: MF, units: 2, lot: [11.8, 16.4],
    bodies: [islBody('batak_hall', 6.2, 9.4, 1, ['isl_rumah_longhouse', 'bedroom', 'bedroom'], { G: 1.9, sh: 3.2, doorW: 1.1 })],
    note: 'multi-family gable-entry Hikau house on heavy round piles with buffalo-horn gables and shared hearth' });
  add({ key: 'iw-house-tongkonan', name: 'Tongkonan Ancestor-Prow House (West)', wealth: MID, types: SF, lot: [10.4, 19.0],
    bodies: [islBody('tongkonan', 5.6, 8.6, 1, ['isl_uma_house'], { G: 2.0, sh: 3.15, doorW: 1.0 })],
    note: 'prow-roofed Hikau tongkonan with horned-gable ancestor shrine-cabinet and carved buffalo-horn post' });
  add({ key: 'iw-house-gadang', name: 'Rumah Gadang Winged Longhouse (West)', wealth: RICH, types: MF, units: 3, lot: [28.0, 15.0],
    bodies: [islBody('gadang', 18.4, 7.2, 1, ['isl_rumah_longhouse', 'isl_uma_house', 'bedroom', 'bedroom'], { G: 2.1, sh: 3.5, doorW: 1.4 })],
    note: 'matrilineal Hikau great longhouse with stepped anjung end-wings, pandan partition screens and warp-looms' });
  add({ key: 'iw-house-chief', name: 'Datu Chief\'s Great Rumah (West)', wealth: RICH, types: SF.concat(['civic']), lot: [24.0, 18.0],
    bodies: [islBody('datu_rumah', 14.0, 8.0, 1, ['isl_chief_hall', 'isl_uma_house'], { G: 2.4, sh: 3.6, doorW: 1.5 })],
    note: 'Hikau datu chief\'s house with carved buffalo-horn stool, drua stick-chart table, ancestor cabinet and weapon racks' });
  add({ key: 'iw-house-tongkonan-great', name: 'Great Tongkonan Lineage House (West)', wealth: RICH, types: MF.concat(['religious']), units: 2, lot: [14.0, 23.0],
    bodies: [islBody('great_tongkonan', 7.4, 12.2, 1, ['isl_chief_hall', 'isl_uma_house', 'isl_uma_house'], { G: 2.3, sh: 3.5, doorW: 1.25 })],
    note: 'tallest Hikau lineage house hung with tiered water-buffalo horns and housing the clan tau-tau shrine-cabinet' });
  add({ key: 'iw-hall', name: 'Seven-Tiered Assembly Hall (West)', wealth: CIVIC, types: ['civic'], residence: false, lot: [37.5, 29.5],
    bodies: [islBody('west_assembly', 24.0, 15.6, 1, ['isl_chief_hall', 'isl_kava_hall', 'war_room'], { G: 3.6, sh: 4.4, doorW: 2.2 })],
    note: 'Hikau seven-tiered horned assembly hall on pointed carved arcades with navigator drua star-chart tables and chief stools' });
  add({ key: 'iw-kava', name: 'Hikau Kava & Betel Pavilion (West)', wealth: MID, types: ['tavern'], residence: false, lot: [15.0, 13.0],
    bodies: [islBody('kava_hall', 9.4, 7.2, 1, ['isl_kava_hall'], { G: 1.5, sh: 3.2, doorW: 1.4 })],
    note: 'raised Hikau kava lodge with carved tanoa bowls, bamboo hibiscus strainers and clam-shell lamps' });
  add({ key: 'iw-weaver', name: 'Hikau Tapa & Ikat Loft (West)', wealth: MID, types: ['industry'], residence: false, lot: [14.0, 12.6],
    bodies: [islBody('weaver', 8.4, 6.8, 1, ['isl_weaver_loft'], { G: 1.4, sh: 3.1, doorW: 1.3 })],
    note: 'raised Hikau weaving house with tapa barkcloth beating anvils and vertical ikat looms' });
  add({ key: 'iw-smithy', name: 'Valapo-Tradition Twin-Bellows Smithy (West)', wealth: MID, types: ['industry'], residence: false, lot: [14.0, 12.6],
    bodies: [islBody('smithy', 8.2, 6.8, 1, ['isl_valapo_smithy'], { G: 0.4, sh: 3.2, doorW: 1.4 })],
    note: 'charcoal iron-forging shed equipped with twin bamboo piston bellows, parang racks and basalt anvils' });
  add({ key: 'iw-shophouse', name: 'Harbour Pearl & Spice Shophouse (West)', wealth: MID, types: ['market/shop'].concat(SF), lot: [12.0, 15.0],
    bodies: [islBody('shophouse', 7.4, 9.6, 2, [['isl_weaver_loft', 'shop'], ['isl_uma_house']], { G: 0.8, sh: 3.1, doorW: 1.35 })],
    note: 'two-storey Hikau harbour shophouse with ground pearl-sorter counter and upper family living quarters' });
  add({ key: 'iw-warehouse', name: 'Tarred-Pile Harbour Godown (West)', wealth: MID, types: ['industry'], residence: false, lot: [16.0, 13.0],
    bodies: [islBody('godown', 10.8, 7.6, 1, ['store'], { G: 1.2, sh: 3.3, doorW: 1.5 })],
    note: 'pile-supported waterfront godown with salted-reef racks, mamuli chests and coir cordage' });

  IX.sets.add({
    set: 'islanders',
    title: 'Ring Sea Islanders: Sikau East (Kautoa / Sumba) & Hikau West (Rumah / Tongkonan)',
    culture: 'islander',
    items: L
  });
})(KratorInteriors);
