/* ======================== Interior set: The Fleet-Born — cFlīt-qBōn (Pelagic Ark-Wards & Arcoforte Caretaker House) ========================
   Pelagic habitation & moot deckhouses of Deep-Ward Anchorage (qDīp-cWād, px [148, 492];
   0 conventional land cottages in the Drownlands!) and Caretaker House quarters at
   Arcoforte / Fleetborn Cove (px [236, 242]) & Farport outer sea-boom:
     - 89c Great Moon-Pool Ark-Catamaran family deckhouse cabins & brucite dive-lockers
     - 89g Coupled 3-Hull Chained Ark-Ward Syndicate Moot & Syzygy Lithophone Raft
     - 89d Paktong Phytomining Smelt-Barge assay & bellows hold
     - 89e Trench-Lip Free-Diver & Caustic-Vent Dive-Locker
     - 89o Monsoon Rain-Catchment & Scurvygrass Mother-Barge Steward Cabin
     - Farport Quarantine-Boom Factor Deckhouse & Arcoforte Bastion Caretaker Flats
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, oct = (R, cx, cz) => SH.circle(R, 8, cx, cz);
  const POOR = 0.32, MID = 0.56, RICH = 0.84, CIVIC = 0.72, AP8 = Math.cos(Math.PI / 8);
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY['fleet-born']) IX.CULTURE_FAMILY['fleet-born'] = ['shore-kin', 'islander', 'generic'];

  const L = [];
  const add = function (it) { it.culture = 'fleet-born'; L.push(it); return it; };

  const fbDeck = (id, w, d, n, program, o) => {
    o = o || {};
    const cx = o.cx || 0, cz = o.cz || 0, sh = o.sh || 3.2;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 1.15 : o.G,
      levels: Array.from({ length: n }, () => ({ h: sh })), wall: o.wall || 0.24, roof: o.roof || 'gable',
      doors: [{ at: [cx + (o.doorX || 0), cz + d / 2], w: o.doorW || 1.2 }], program: program
    };
  };

  /* ---------------- PELAGIC ARK-FLEET RESIDENCES & CARETAKER FLATS */
  add({ key: 'fb_ark_catamaran_cabin', name: 'Moon-Pool Ark-Catamaran Family Deckhouse (89c)', wealth: MID, types: SF, lot: [14.0, 12.0],
    bodies: [fbDeck('deckhouse', 9.6, 7.8, 1, ['fb_ark_cabin'], { G: 1.4, sh: 3.2 })],
    note: 'cambered drift-teak deckhouse astride an 89c moon-pool hull with whale-rib hammock berths, gimbaled galley stove, paktong sea-chest and brined-roe casks' });
  add({ key: 'fb_chained_ward_berths', name: 'Chained Ark-Ward Three-Hull Crew Cabins (89g)', wealth: MID, types: MF, units: 2, lot: [20.0, 12.4],
    bodies: [
      fbDeck('port_hull', 8.2, 8.0, 1, ['fb_ark_cabin'], { cx: -5.2, G: 1.45, sh: 3.2 }),
      fbDeck('starboard_hull', 8.2, 8.0, 1, ['fb_ark_cabin'], { cx: 5.2, G: 1.45, sh: 3.2 })
    ],
    note: 'twin coupled catamaran deckhouses linked by sawn-nephrite ball-and-socket gangways in Deep-Ward Great Ward-Ring' });
  add({ key: 'fb_cistern_barge_quarters', name: 'Monsoon Rain-Cistern Mother-Barge Steward Quarters (89o)', wealth: POOR, types: SF, lot: [13.2, 11.4],
    bodies: [fbDeck('steward', 9.0, 7.6, 1, ['fb_ark_cabin'], { G: 1.35, sh: 3.1 })],
    note: 'aft freshwater-steward cabin beneath the butterfly catechu rain-catchment awning' });
  add({ key: 'fb_arcoforte_bastion_flat', name: 'Arcoforte Neocliff Caretaker House Terrace Flat', wealth: RICH, types: SF, lot: [16.4, 13.8],
    bodies: [fbDeck('bastion_flat', 12.4, 9.4, 2, [['fb_ward_moot', 'kitchen'], ['bedroom', 'bedroom']], { G: 0.6, sh: 3.5, wall: 0.34, roof: 'flat' })],
    note: 'refitted Soleri neocliff bastion apartment dressed by the 420 Fleet-Born Caretakers of Fleetborn Cove' });

  /* ---------------- SYNDICATE MOOT, LITHOPHONE SANCTUARY, DIVE LOCKERS & SMELT HOLDS */
  add({ key: 'fb_chain_syndic_moot_raft', name: 'Great Ward-Ring Chain-Syndic Moot & Chart Deckhouse', wealth: RICH, types: ['civic'], residence: false, lot: [19.0, 16.0],
    bodies: [fbDeck('moot_hall', 14.4, 11.2, 1, ['fb_ward_moot', 'study'], { G: 1.5, sh: 3.9, doorW: 1.5 })],
    note: 'floating council chamber of qDīp-cWād around the gimbaled paktong saloon table, Chain-Syndic whalebone chair, and knotted catechu clan ledgers' });
  add({ key: 'fb_syzygy_lithophone_sanctuary', name: 'Double-Dark Syzygy Lithophone & Clickporpoise Shrine Raft', wealth: RICH, types: ['religious', 'civic'], residence: false, lot: [16.8, 16.8],
    bodies: [{ id: 'sanctuary', poly: oct(6.0), y: 1.35, levels: [{ h: 4.1 }], wall: 0.26, roof: 'flat',
      doors: [{ at: [0, +(6.0 * AP8).toFixed(3)], w: 1.5 }], program: ['fb_ward_moot'] }],
    note: 'octagonal moon-pool pavilion housing the 7-bar sawn-nephrite syzygy lithophone and luminescent frost-coral clickporpoise shrine' });
  add({ key: 'fb_trench_dive_locker_tender', name: 'Trench-Lip Vent-Diver Locker & Brucite Soap Bath (89e)', wealth: CIVIC, types: ['industry', 'infrastructure'], residence: false, lot: [15.8, 12.6],
    bodies: [fbDeck('dive_locker', 11.8, 8.8, 1, ['fb_dive_locker'], { G: 1.25, sh: 3.4, doorW: 1.35 })],
    note: 'post-dive neutralising room with pH 11.4 brucite marine-soap soak-tubs, sawn-nephrite jettison weight racks and trench sounding charts' });
  add({ key: 'fb_paktong_smelt_barge_hold', name: 'Paktong Phytomining Smelt-Barge Assay Hold (89d)', wealth: CIVIC, types: ['industry'], residence: false, lot: [16.2, 12.8],
    bodies: [fbDeck('smelt_hold', 12.2, 9.0, 1, ['fb_smelt_hold', 'store'], { G: 1.3, sh: 3.6, doorW: 1.45 })],
    note: 'non-ferrous foundry deckhouse smelting tealcoppice nickel bio-ash with roasted Cu-Zn ore into silvery notched paktong ingots' });
  add({ key: 'fb_farport_boom_factor_house', name: 'Farport Outer-Boom Quarantine Factor Deckhouse', wealth: RICH, types: ['market/shop', 'civic'], residence: false, lot: [15.4, 12.4],
    bodies: [fbDeck('factor_cabin', 11.4, 8.6, 1, ['fb_ward_moot', 'store'], { G: 1.25, sh: 3.4 })],
    note: 'contactless trade-ledger cabin moored at Farport outer sea-boom (px [248, 585]) and Floating City D4' });
  add({ key: 'fb_prou_torre_refuge_keep', name: 'Drownlands Prou-Torre Tsunami Inundation Refuge Chamber', wealth: CIVIC, types: ['infrastructure', 'military'], residence: false, lot: [14.6, 14.6],
    bodies: [{ id: 'refuge_vault', poly: oct(5.2), y: 4.2, levels: [{ h: 3.6 }, { h: 3.6 }], wall: 0.52, roof: 'flat',
      doors: [{ at: [0, +(5.2 * AP8).toFixed(3)], w: 1.15 }], program: [['store', 'guard'], ['fb_dive_locker']] }],
    note: 'knife-prowed columnar-basalt inundation tower (+22 m dogged hatches) storing emergency kelp-flask rations and hydrophone gear above Ghost-Tsunami runup' });

  IX.sets.add({ set: 'fleet-born', title: 'The Fleet-Born (cFlīt-qBōn): Deep-Ward Ark-Wards & Caretaker House', culture: 'fleet-born', items: L });
})(KratorInteriors);
