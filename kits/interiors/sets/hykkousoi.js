/* ======================== Interior set: Hykkousoi (League of Amphitriton) ========================
   Ys & the Seven Cities of the League of Amphitriton (Ys, Tethis, Trigon, Pontus, Nereus, Ybera,
   Nephtos): zero-electrical shell-grown & karst-marble architecture furnished from the 24-piece
   Hykkousoi masterwork catalog (gill-safe klinai couches & Archon nacre thrones, drowned-genelab
   bioluminescent culture-vial vitrines, Kallipolis murex & aril-blue dye vats, abalone gill-misting
   wash stands, bronze tripod braziers, olive-wood sea-wine amphora stands, Nephtos trireme oar racks,
   spiraled nautilus chandeliers, Greek wave-meander mosaic screens, and the 14 Ys shell-grown pieces).
   ============================================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const POOR = 0.34, MID = 0.58, RICH = 0.88, CIVIC = 0.82;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.hykkousoi) {
    IX.CULTURE_FAMILY.hykkousoi = ['shore-kin', 'islander', 'talia', 'iziz', 'generic', 'scrap'];
  }

  const L = [];
  const add = function (it) { it.culture = 'hykkousoi'; L.push(it); return it; };

  const hykBody = function (id, w, d, n, program, o) {
    o = o || {};
    const cx = o.cx == null ? 0 : o.cx;
    const cz = o.cz == null ? 0 : o.cz;
    const sh = o.sh == null ? 3.4 : o.sh;
    const doorX = o.doorX == null ? 0 : o.doorX;
    const doorW = o.doorW == null ? 1.4 : o.doorW;
    return {
      id: id,
      poly: rect(w, d, cx, cz),
      y: o.G == null ? 0.45 : o.G,
      levels: Array.from({ length: n }, function () { return { h: sh }; }),
      wall: o.wall == null ? 0.30 : o.wall,
      roof: o.roof || 'hip',
      doors: o.doors || [{ at: [cx + doorX, cz + d / 2], w: doorW }],
      program: program
    };
  };

  /* ---------------- DWELLINGS: DIVER COTS, HOST PODS & TRUEBORN MARBLE OIKOI ---------------- */
  add({
    key: 'hyk-fisher-shell-cot',
    name: 'Barnacle and Shell-Lime Pearl-Diver Cot',
    wealth: POOR, types: SF, lot: [13.6, 12.4],
    bodies: [hykBody('diver_cot', 8.8, 7.6, 1, ['cottage'], { G: 0.40, sh: 3.1, doorW: 1.3 })],
    note: 'humble coastal pearl-diver cot furnished with a shell cradle bed, barnacle sea chest, oyster larder and hearth basin'
  });

  add({
    key: 'hyk-scallop-pod-tenement',
    name: 'Ys Accreted Scallop-Stack Host Pod Pair',
    wealth: MID, types: MF, units: 2, lot: [18.8, 13.6],
    bodies: [
      hykBody('west_pod', 7.8, 7.8, 1, ['cottage'], { cx: -4.2, G: 0.55, sh: 3.25, doorW: 1.3 }),
      hykBody('east_pod', 7.8, 7.8, 1, ['cottage'], { cx: 4.2, G: 0.55, sh: 3.25, doorW: 1.3 })
    ],
    note: 'twin shell-grown residential pods cantilevered on an Ancient Scallop Stack plate with nacre chests, abalone wash stands and amphora racks'
  });

  add({
    key: 'hyk-pearlmonger-oikos',
    name: 'Trueborn Pearlmonger Two-Storey Marble Oikos',
    wealth: RICH, types: SF, lot: [18.4, 15.6],
    bodies: [hykBody('oikos', 12.2, 9.4, 2, [['living', 'study'], ['bedroom', 'bedroom']], { G: 0.60, sh: 3.5, doorW: 1.5 })],
    note: 'prosperous Trueborn townhouse with gill-safe klinai couches, wave-meander mosaic screens, abalone misting washbasins and nautilus biolume chandeliers'
  });

  /* ---------------- CIVIC, GENELAB, SACRED, DYEWORKS, SYMPOSIUM & NAVAL ---------------- */
  add({
    key: 'hyk-amphitriton-archon-court',
    name: 'Bouleuterion and Archon Nacre Court of Amphitriton',
    wealth: RICH, types: ['civic'], residence: false, lot: [24.0, 18.0],
    bodies: [hykBody('archon_hall', 17.2, 11.6, 1, ['audience', 'hall'], { G: 0.75, sh: 4.2, doorW: 1.9 })],
    note: 'League council hall seating the Archon on a gill-safe tridacna-nacre throne beneath six-shell nautilus bioluminescent chandeliers'
  });

  add({
    key: 'hyk-drowned-genelab-archive',
    name: 'Ys Drowned-Genelab Lens Scriptorium and Bio-Archive',
    wealth: 0.72, types: ['civic'], residence: false, lot: [20.4, 15.2],
    bodies: [hykBody('genelab_archive', 14.8, 9.8, 1, ['library', 'study'], { G: 0.60, sh: 3.9, doorW: 1.6 })],
    note: 'zero-electric biological archive housing bioluminescent culture-vial vitrines, honeycomb shell scroll-racks and navigator chart tables'
  });

  add({
    key: 'hyk-kallipolis-murex-dyeworks',
    name: 'Kallipolis Bay-Purple Murex and Aril-Blue Dyeworks',
    wealth: MID, types: ['industry', 'market/shop'], residence: false, lot: [19.2, 14.4],
    bodies: [hykBody('dyeworks_loft', 13.6, 8.8, 1, ['workshop', 'store'], { G: 0.35, sh: 3.4, doorW: 1.6 })],
    note: 'ventilated stone-and-olive dyehouse simmering crushed murex purple and aril-blue vats beside amphora stands and pearl-grading tables'
  });

  add({
    key: 'hyk-resinated-wine-symposium-inn',
    name: 'Harbour Resinated Sea-Wine Symposium Tavern',
    wealth: MID, types: ['tavern'], residence: false, lot: [19.6, 15.0],
    bodies: [hykBody('symposium_hall', 13.8, 9.4, 1, ['tavern', 'kitchen'], { G: 0.45, sh: 3.5, doorW: 1.6 })],
    note: 'waterfront symposium tavern with sea-linen cushion rings, pointed sea-wine amphora stands, salt-fish racks and bronze tripod braziers'
  });

  add({
    key: 'hyk-tridacna-tide-sanctuary',
    name: 'Octagonal Tridacna Nacre and Biolume Tide Sanctuary',
    wealth: CIVIC, types: ['religious', 'civic'], residence: false, lot: [16.4, 16.4],
    bodies: [{
      id: 'tide_oct',
      poly: circle(5.8, 8),
      y: 0.70,
      levels: [{ h: 3.9 }],
      wall: 0.34,
      roof: 'hip',
      doors: [{ at: [0, +(5.8 * Math.cos(Math.PI / 8)).toFixed(3)], w: 1.6 }],
      program: ['shrine']
    }],
    note: 'karst-marble tide sanctuary housing nacre tide-niches, abalone purification basins and Amphitriton bronze tripod braziers'
  });

  add({
    key: 'hyk-nephtos-trireme-arsenal',
    name: 'Nephtos Slipway Oar-Loft and Marine Barracks',
    wealth: MID, types: ['civic', 'infrastructure'], residence: false, lot: [20.6, 14.8],
    bodies: [hykBody('trireme_arsenal', 15.0, 9.2, 1, ['armoury', 'barracks'], { G: 0.45, sh: 3.6, doorW: 1.7 })],
    note: 'naval arsenal racking tapered bronze-shod trireme oars, boarding drepane polearms, net floats and gill-safe marine berths'
  });

  add({
    key: 'hyk-tethis-rib-forge-house',
    name: 'Tethis Salvaged Arcology-Rib Foundry and Store',
    wealth: MID, types: ['industry'], residence: false, lot: [17.4, 13.8],
    bodies: [hykBody('tethis_smithy', 11.8, 8.4, 1, ['smithy', 'store'], { G: 0.35, sh: 3.4, doorW: 1.6 })],
    note: 'coastal forge reworking salvaged Tethis pre-Cataclysm arcology steel ribs alongside cast naval bronze fittings'
  });

  IX.sets.add({
    set: 'hykkousoi',
    title: 'Hykkousoi: Ys & the Seven Cities of the League of Amphitriton',
    culture: 'hykkousoi',
    items: L
  });
})(KratorInteriors);
