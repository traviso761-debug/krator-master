/* ======================== Interior set: Yusar — Carcosa & The Wheel (kits/ancients 89j-wheel) ========================
   Interiors of the Yusar-speaking cybernetic enclaves of Carcosa and the inhabited
   rim-towers, promenade spokes, Si-ho quarantine wards, and central Hub of the
   2,840 m Wheel arcology (culture: 'yusar', chained to ancient / ancients-salvage /
   post-apoc / scrap / generic).
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, oct = (R, cx, cz) => SH.circle(R, 8, cx, cz);
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.yusar) IX.CULTURE_FAMILY.yusar = ['ancient', 'ancients-salvage', 'post-apoc', 'scrap', 'generic'];

  const L = [];
  const add = function (it) { it.culture = 'yusar'; L.push(it); return it; };
  const AP8 = Math.cos(Math.PI / 8);

  const ywRect = (id, w, d, n, program, o) => {
    o = o || {};
    const cx = o.cx || 0, cz = o.cz || 0, sh = o.sh || 3.4;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 0.3 : o.G,
      levels: Array.from({ length: n }, () => ({ h: sh })), wall: 0.28, roof: 'flat',
      doors: [{ at: [cx + (o.doorX || 0), cz + d / 2], w: o.doorW || 1.25 }], program: program
    };
  };

  /* ---------------- CARCOSA ENCLAVE & SALVAGE CLINICS */
  add({ key: 'yw_carcosa_salvager_bunk', name: 'Carcosa bulkhead salvager cabin', wealth: 0.45, types: SF, lot: [12, 10],
    bodies: [ywRect('cabin', 9.2, 7.4, 1, ['yw_spoke_bunk'], { sh: 3.2 })],
    note: 'sealed Ancient bulkhead habitat fitted with cryo-pallet, ration locker and radiation baffle' });
  add({ key: 'yw_carcosa_cyber_clinic', name: 'Carcosa porcelain-chassis surgical clinic', wealth: 0.82, types: ['civic', 'industry'], residence: false, lot: [16, 13],
    bodies: [ywRect('clinic', 12.6, 9.6, 1, ['yw_cyber_clinic', 'store'], { sh: 3.8 })],
    note: 'cleanroom surgical bay with articulated cyber-chair, biogel regeneration vat and porcelain limb rack' });
  add({ key: 'yw_carcosa_listener_shrine', name: 'Listener copper-mesh Faraday sanctuary', wealth: 0.85, types: ['religious', 'civic'], residence: false, lot: [15, 14],
    bodies: [{ id: 'faraday_dome', poly: oct(5.6), y: 0.35, levels: [{ h: 4.2 }], wall: 0.3, roof: 'flat',
      doors: [{ at: [0, +(5.6 * AP8).toFixed(3)], w: 1.4 }], program: ['yw_hub_sanctum'] }],
    note: 'grounded octagonal Faraday cage sanctuary monitoring Ancient carrier waves' });
  add({ key: 'yw_carcosa_alkali_cell_shop', name: 'Alkali-cell rebuilder & drone workshop', wealth: 0.56, types: ['industry', 'market/shop'], residence: false, lot: [16, 12],
    bodies: [ywRect('workshop', 12.8, 8.8, 2, [['workshop', 'shop'], ['store']], { sh: 3.4 })],
    note: 'electrolyte charging bench and tri-rotor survey drone maintenance bay' });

  /* ---------------- THE WHEEL: RIM TOWERS, SPOKES, SI-HO WARDS & CENTRAL HUB */
  add({ key: 'yw_wheel_rim_tower_apartments', name: 'Wheel rim-tower terraced apartments', wealth: 0.52, types: MF, units: 3, lot: [18, 14],
    bodies: [ywRect('terrace', 14.2, 9.6, 3, [['yw_spoke_bunk'], ['yw_spoke_bunk'], ['yw_spoke_bunk']], { sh: 3.3 })],
    note: 'three stacked apartment decks built into the 256 m rim-tower window bays' });
  add({ key: 'yw_wheel_rim_decon_gate', name: 'Wheel rim-spoke decontamination airlock & dosimeter post', wealth: 0.58, types: ['infrastructure', 'military'], residence: false, lot: [16, 12],
    bodies: [ywRect('airlock', 12.4, 8.4, 1, ['yw_cyber_clinic', 'guard'], { sh: 3.5 })],
    note: 'rim-bridge checkpoint with decon shower stalls, film-badge dosimeter tally racks and Spek-Stak warning boards' });
  add({ key: 'yw_wheel_spoke_cryo_vault', name: 'Wheel promenade-spoke cryo-sarcophagus vault', wealth: 0.84, types: ['funerary', 'religious'], residence: false, lot: [18, 14],
    bodies: [ywRect('vault', 14.0, 9.8, 1, ['dormitory', 'yw_hub_sanctum'], { sh: 3.8 })],
    note: 'pressurized spoke undercroft keeping ancestral cybernetic sleepers in frosted cryo-sarcophagi' });
  add({ key: 'yw_wheel_siho_containment_ward', name: 'Si-ho sealed Veil-taint containment ward', wealth: 0.62, types: ['military', 'civic'], residence: false, lot: [18, 14],
    bodies: [ywRect('ward', 13.6, 9.4, 1, ['store', 'yw_cyber_clinic'], { sh: 3.6 })],
    note: 'lead-baffled quarantine vault holding sealed Si-ho Veil relics behind bismuth-glass screens' });
  add({ key: 'yw_wheel_hub_phylactery_sanctum', name: 'Wheel Central Hub Cyberlich Phylactery Sanctum', wealth: 0.92, types: ['religious', 'civic'], residence: false, lot: [24, 24],
    bodies: [{ id: 'hub_lobe', poly: oct(8.4), y: 0.5, levels: [{ h: 5.2 }], wall: 0.36, roof: 'flat',
      doors: [{ at: [0, +(8.4 * AP8).toFixed(3)], w: 1.8 }], program: ['yw_hub_sanctum', 'yw_cyber_clinic'] }],
    note: 'eight-lobed central tower communion chamber around the core-memory phylactery plinth and 4-arm neural busbar console' });
  add({ key: 'yw_wheel_drone_hangar', name: 'Wheel light-well survey-drone hangar', wealth: 0.55, types: ['infrastructure', 'industry'], residence: false, lot: [16, 13],
    bodies: [ywRect('hangar', 12.6, 9.2, 1, ['workshop', 'store'], { doorW: 2.2, sh: 4.0 })],
    note: 'light-well rim gantry servicing Carcosa/Wheel optical survey drones' });

  IX.sets.add({ set: 'yusar-wheel', title: 'Yusar: Carcosa Cyber-Enclave & The Wheel Arcology', culture: 'yusar', items: L });
})(KratorInteriors);
