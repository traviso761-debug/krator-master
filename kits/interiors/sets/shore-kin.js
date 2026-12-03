/* ======================== Interior set: Shore-Kin (kits/shore-kin) ========================
   All 16 building definitions in kits/shore-kin/src/{50-sk-houses,58-sk-works}.js across the
   5 Arch Hinterland Client Villages (Pycnandra-Clamps, Kauri-Chute, Seep-Walk, Dyke-Roast,
   Sill-Pans) and the Harbour Client Work-Bench at Fleetborn Cove (px [236, 242]):
     1–8:   sk_stilt_cot, sk_boardwalk_shack, sk_crib_rowhouse, sk_hex_lime_house,
            sk_serpentine_lodge, sk_compound_house, sk_byssus_court, sk_client_hall
     9–16:  sk_ash_kelp_kiln, sk_spar_sawpit, sk_ropewalk_pitch, sk_paktong_foundry,
            sk_fish_saltery, sk_lime_kiln, sk_boat_grid_shed, sk_tide_shrine
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle, hex = (R, cx, cz) => circle(R, 6, cx, cz);
  const POOR = 0.28, MID = 0.54, RICH = 0.84, CIVIC = 0.70, AP6 = Math.cos(Math.PI / 6);
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY['shore-kin']) IX.CULTURE_FAMILY['shore-kin'] = ['fleet-born', 'islander', 'eternian', 'generic'];

  const L = [];
  const add = function (it) { it.culture = 'shore-kin'; L.push(it); return it; };

  const skBody = (id, w, d, n, program, o) => {
    o = o || {};
    const cx = o.cx || 0, cz = o.cz || 0, sh = o.sh || 3.1;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 0.68 : o.G,
      levels: Array.from({ length: n }, () => ({ h: sh })), wall: o.wall || 0.28, roof: o.roof || 'gable',
      doors: [{ at: [cx + (o.doorX || 0), cz + d / 2], w: o.doorW || 1.25 }], program: program
    };
  };

  /* ---------------- HOUSES, COMPOUNDS & CLIENT MOOT HALL (50-sk-houses.js: 1–8) */
  add({ key: 'sk_stilt_cot', name: 'Arched-Socle Fisherman Stilt Cot', wealth: POOR, types: SF, lot: [13.6, 14.8],
    bodies: [skBody('cot', 8.4, 7.2, 1, ['sk_stilt_home'], { cz: -1.2, G: 0.82, sh: 3.0 })],
    note: 'poor fisherman and half-diver stilt house on an arched pillow-basalt and laterite flood socle' });
  add({ key: 'sk_boardwalk_shack', name: 'Tarred-Crib Salvage Plank and Paperbark Shack', wealth: POOR, types: SF, lot: [13.4, 14.2],
    bodies: [skBody('shack', 8.2, 7.0, 1, ['sk_stilt_home'], { cz: -0.9, G: 0.68, sh: 2.95 })],
    note: 'salvaged ship hull-plank and Melaleuca paperbark shore cot on braced tarred mangrove-pile cribs' });
  add({ key: 'sk_crib_rowhouse', name: 'Yard-Crew Mangrove-Boardwalk Rowhouse', wealth: POOR, types: MF, units: 2, lot: [18.6, 13.8],
    bodies: [
      skBody('west_flat', 7.0, 7.2, 1, ['sk_stilt_home'], { cx: -3.6, cz: -1.0, G: 0.74, sh: 3.0 }),
      skBody('east_flat', 7.0, 7.2, 1, ['sk_stilt_home'], { cx: 3.6, cz: -1.0, G: 0.74, sh: 3.0 })
    ],
    note: 'two-family Shore-Kin yard-crew rowhouse on shared arched laterite piers and tarred mangrove boardwalk' });
  add({ key: 'sk_hex_lime_house', name: 'Hexagonal Shell-Limewash Artisan House', wealth: MID, types: SF, lot: [14.6, 15.4],
    bodies: [{ id: 'hex_house', poly: hex(5.0, 0, -0.2), y: 0.64, levels: [{ h: 3.25 }], wall: 0.30, roof: 'hip',
      doors: [{ at: [0, +(-0.2 + 5.0 * AP6).toFixed(3)], w: 1.35 }], program: ['sk_stilt_home'] }],
    note: 'six-sided shell-limewashed pumice and laterite artisan house with pierced brucite-travertine screens' });
  add({ key: 'sk_serpentine_lodge', name: 'Battered Serpentinite and Mangrove-Rib Clan Lodge', wealth: MID, types: MF, units: 2, lot: [17.2, 17.8],
    bodies: [{ id: 'ring_lodge', poly: circle(5.6, 10, 0, -0.5), y: 0.56, levels: [{ h: 3.3 }], wall: 0.38, roof: 'flat',
      doors: [{ at: [0, +(-0.5 + 5.6 * Math.cos(Math.PI / 10)).toFixed(3)], w: 1.4 }],
      program: ['sk_stilt_home', 'sk_stilt_home'] }],
    note: 'extended-family battered green serpentinite ring-wall lodge beneath steamed mangrove-knee & whale-rib vault' });
  add({ key: 'sk_compound_house', name: 'Shipwright Two-Storey Socle and Tiered-Roof House', wealth: RICH, types: SF.concat(['market/shop']), lot: [18.4, 17.8],
    bodies: [skBody('manor', 10.4, 8.4, 2, [['sk_client_moot', 'kitchen'], ['bedroom', 'bedroom']], { cx: -1.0, cz: -1.8, G: 0.92, sh: 3.25 })],
    note: 'prosperous factor and master-shipwright two-storey house with shell-limewashed ground tally hall and Araucaria upper gallery' });
  add({ key: 'sk_byssus_court', name: 'Sea-Byssus and Catechu Courtyard House', wealth: RICH, types: MF.concat(['market/shop']), units: 2, lot: [20.4, 19.2],
    bodies: [
      skBody('weaver_hall', 15.6, 6.2, 1, ['sk_harbour_works', 'sk_client_moot'], { cz: -4.1, G: 0.66, sh: 3.35 }),
      skBody('west_wing', 4.6, 7.2, 1, ['sk_stilt_home'], { cx: -5.8, cz: 3.0, G: 0.66, sh: 3.05 }),
      skBody('east_wing', 4.6, 7.2, 1, ['sk_stilt_home'], { cx: 5.8, cz: 3.0, G: 0.66, sh: 3.05 })
    ],
    note: 'multi-family golden sea-byssus weaver and catechu-dyer courtyard house around a brucite rinsing basin' });
  add({ key: 'sk_client_hall', name: 'Shore-Kin Client Moot and Paktong Tally Hall', wealth: RICH, types: ['civic', 'market'], residence: false, lot: [22.8, 23.6],
    bodies: [{ id: 'moot_rotunda', poly: hex(6.2), y: 1.08, levels: [{ h: 4.15 }], wall: 0.34, roof: 'hip',
      doors: [{ at: [0, +(6.2 * AP6).toFixed(3)], w: 1.75 }], program: ['sk_client_moot'] }],
    note: 'hexagonal shell-limewash moot and paktong assay hall encircled by a brucite-travertine colonnade' });

  /* ---------------- HINTERLAND WORKS, HARBOUR SHEDS & TIDE SHRINE (58-sk-works.js: 9–16) */
  add({ key: 'sk_ash_kelp_kiln', name: 'Pycnandra Nickel-Ash Clamp and Kelp Kiln', wealth: POOR, types: ['industry'], residence: false, lot: [18.8, 15.4],
    bodies: [skBody('ash_shed', 6.0, 6.8, 1, ['sk_harbour_works'], { cx: -4.8, cz: -1.8, G: 0.36, sh: 2.95 })],
    note: 'Pycnandra nickel-shrub bio-ash sifting storehouse beside turf-sealed ash clamps' });
  add({ key: 'sk_spar_sawpit', name: 'Araucaria Spar Saw-Pit and Knee Steaming Trough', wealth: MID, types: ['industry'], residence: false, lot: [20.4, 16.2],
    bodies: [skBody('sawyer_shed', 6.4, 7.8, 1, ['sk_harbour_works'], { cx: -5.2, cz: -1.7, G: 0.42, sh: 3.1 })],
    note: 'Agathis and Araucaria spar-cutter pattern loft beside the whip-saw trestle and mangrove-knee steaming trough' });
  add({ key: 'sk_ropewalk_pitch', name: 'Coir and Byssus Ropewalk and Bitumen Boiler', wealth: MID, types: ['industry'], residence: false, lot: [22.4, 14.6],
    bodies: [skBody('cordage_loft', 6.4, 7.2, 1, ['sk_harbour_works'], { cx: -6.4, cz: -1.4, G: 0.42, sh: 3.05 })],
    note: 'coir, Hibiscus bast and spun sea-byssus cordage loft feeding the sharkskin-shaded ropewalk' });
  add({ key: 'sk_paktong_foundry', name: 'Paktong Cupola Foundry and Nickel-Ash Roast Yard', wealth: RICH, types: ['industry'], residence: false, lot: [20.6, 17.2],
    bodies: [skBody('assay_hall', 8.0, 8.4, 1, ['sk_harbour_works', 'sk_client_moot'], { cx: -4.2, cz: -1.6, G: 0.54, sh: 3.45 })],
    note: 'serpentinite and limewash assay, bellows and paktong ingot-weighing hall beside the cupola furnace' });
  add({ key: 'sk_fish_saltery', name: 'Intertidal Fish Weir, Brucite Salt Pans and Smokehouse', wealth: POOR, types: ['industry', 'farm'], residence: false, lot: [21.2, 17.6],
    bodies: [skBody('smokehouse', 6.8, 5.8, 1, ['sk_harbour_works'], { cx: -5.6, cz: -3.3, G: 0.46, sh: 3.05 })],
    note: 'laterite and paperbark mullet smokehouse overlooking brucite solar salt pans and V-weir channel' });
  add({ key: 'sk_lime_kiln', name: 'Draw-Arch Shell and Limeshelf Travertine Kiln', wealth: POOR, types: ['industry'], residence: false, lot: [17.6, 15.4],
    bodies: [skBody('slaking_shed', 6.0, 7.0, 1, ['store'], { cx: -4.4, cz: -1.5, G: 0.38, sh: 2.95 })],
    note: 'shell-lime slaking and cask shed beside the battered serpentinite draw-arch kiln' });
  add({ key: 'sk_boat_grid_shed', name: 'Tarred Mangrove-Crib Skiff and Tender Repair Shed', wealth: MID, types: ['industry', 'infrastructure'], residence: false, lot: [16.8, 20.4],
    bodies: [skBody('bench_aisle', 5.6, 12.0, 1, ['sk_harbour_works'], { cx: 3.4, cz: -1.0, G: 0.58, sh: 3.85 })],
    note: 'shipwright workbench aisle alongside the open tidal slipway and careened tender frame' });
  add({ key: 'sk_tide_shrine', name: 'Stepped Serpentinite and Paktong Tide-Post Shrine', wealth: MID, types: ['religious', 'civic'], residence: false, lot: [16.4, 17.2],
    bodies: [{ id: 'shrine_cell', poly: hex(4.2, 0, -1.6), y: 0.88, levels: [{ h: 3.45 }], wall: 0.32, roof: 'hip',
      doors: [{ at: [0, +(-1.6 + 4.2 * AP6).toFixed(3)], w: 1.55 }], program: ['shrine'] }],
    note: 'hexagonal brucite and serpentinite sanctuary behind the paktong-ringed Double-Dark tide-gauge post' });

  IX.sets.add({ set: 'shore-kin', title: 'Shore-Kin: Arch Client Villages & Harbour Yard Works', culture: 'shore-kin', items: L });
})(KratorInteriors);
