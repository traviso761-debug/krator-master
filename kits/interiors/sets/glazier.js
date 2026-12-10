/* ======================== Interior set: Glaziers (Laitwal / The Mara) ========================
   Compact 0.94x nocturnal-eyed Tungang-Xanadu diaspora of Opal Valley — Laitwal (Lightwall),
   Opal-Ford and Iridescent (kits/tungang/PLAN.md sections 1.4, 3.4, 4): Loj Steward & Never-Coming
   Train Timetable Hall, Stair-Foot Fifth Vein-Register Assay Chancery, Wet-Wire Potch & Crystal-Opal
   Lens Lapidary, Oidong Seeing-Mirror & Prism Study, Cholet Samovar & Celadon Tea Hall, Precast
   Tunnel-Ring Delvers' Bunkhouse, and Whitewashed Cholet Adit Residence — furnished from the 18
   bespoke Glazier catalog pieces in krator-master-furniture-glazier.js.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const POOR = 0.32, MID = 0.58, RICH = 0.86, CIVIC = 0.82;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.glazier) IX.CULTURE_FAMILY.glazier = ['tungang', 'xanadu', 'order', 'generic', 'scrap'];

  const L = [];
  const add = function (it) { it.culture = 'glazier'; L.push(it); return it; };

  const glzBody = function (id, w, d, n, program, o) {
    o = o || {};
    const cx = o.cx == null ? 0 : o.cx, cz = o.cz == null ? 0 : o.cz;
    const sh = o.sh == null ? 3.1 : o.sh;
    const doorX = o.doorX == null ? 0 : o.doorX, doorW = o.doorW == null ? 1.35 : o.doorW;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 0.42 : o.G,
      levels: Array.from({ length: n }, function () { return { h: sh }; }),
      wall: o.wall == null ? 0.30 : o.wall, roof: o.roof || 'flat',
      doors: o.doors || [{ at: [cx + doorX, cz + d / 2], w: doorW }],
      program: program
    };
  };

  add({ key: 'glz-loj-timetable-steward-hall', name: 'Laitwal Loj Steward & Never-Coming Train Timetable Hall', wealth: CIVIC,
    types: ['civic', 'religious'], residence: false, lot: [20.0, 15.0],
    bodies: [glzBody('loj_hall', 13.6, 9.4, 2, [['hall', 'shrine'], ['audience', 'study']], { G: 0.55, sh: 3.4, doorW: 1.6 })],
    note: 'Potala-battered cholet and gilt loj hall centered on the whitewashed steward seat, gilded Timetable of the Train That Never Comes, opal click-wheels and iridescent lotus altar' });

  add({ key: 'glz-stair-foot-vein-chancery', name: 'Stair-Foot Fifth Assay & Vein-Register Chancery', wealth: RICH,
    types: ['civic', 'market/shop'], residence: false, lot: [17.0, 13.6],
    bodies: [glzBody('vein_chancery', 11.2, 8.2, 1, ['study', 'hall'], { G: 0.50, sh: 3.2, doorW: 1.45 })],
    note: 'treaty assay house hung with Order-blue cloisonne Register of the Veins plaques, Oidong-backed silvered seeing-mirror desks and leaded moonglass folding screens' });

  add({ key: 'glz-potch-lens-lapidary', name: 'Milky-Tarn Wet-Wire Moonglass & Crystal-Opal Lapidary', wealth: MID,
    types: ['industry'], residence: false, lot: [17.4, 13.4],
    bodies: [glzBody('lapidary', 11.6, 8.0, 1, ['workshop', 'store'], { G: 0.38, sh: 3.1, doorW: 1.45 })],
    note: 'wet-cutting glazier workshop fitted with silica-dust respirator mask racks, copper-drip glass benches, opaline pigment querns and lime-insulated cullet annealing coffers' });

  add({ key: 'glz-celadon-samovar-teahall', name: 'Cholet Samovar & Crackle-Celadon Tea Hall', wealth: MID,
    types: ['tavern'].concat(SF), lot: [18.4, 14.4],
    bodies: [glzBody('tea_hall', 12.2, 8.8, 2, [['living', 'kitchen'], ['bedroom', 'study']], { G: 0.45, sh: 3.1, doorW: 1.45 })],
    note: 'dusk-lit Laitwal tea house with Xanadui medallion carpets, brass charcoal-brazier samovar urns, low celadon tea boards and pierced hanging brass lanterns below the keeper divan suite' });

  add({ key: 'glz-tunnel-ring-delver-barracks', name: 'Precast Tunnel-Ring Potch-Delver Bunkhouse', wealth: POOR,
    types: MF, units: 2, lot: [18.8, 13.2],
    bodies: [
      glzBody('west_ring', 7.4, 7.6, 1, ['cottage'], { cx: -3.9, G: 0.35, sh: 2.95, doorW: 1.3 }),
      glzBody('east_ring', 7.4, 7.6, 1, ['dormitory', 'kitchen'], { cx: 3.9, G: 0.35, sh: 2.95, doorW: 1.3 })
    ],
    note: 'twin salvaged Ancient tunnel-ring galleries whitewashed in cholet lime with 0.94x double-tier ring bunks, silica-mask racks, moonglass wax lanterns, annealing chests and lotus-root larders' });

  add({ key: 'glz-cholet-gaphar-residence', name: 'Whitewashed Cholet Gaphar Master\'s House', wealth: RICH,
    types: SF, lot: [16.6, 14.0],
    bodies: [glzBody('gaphar_house', 10.6, 8.4, 2, [['living', 'antechamber'], ['bedroom', 'study']], { G: 0.50, sh: 3.15, doorW: 1.4 })],
    note: 'two-storey Opal-Ford glassmaster home with dust-mask vestibule, leaded moonglass screen, samovar tea-urn hearth, celadon lotus-root larder, cholet cushion divan and seeing-mirror desk' });

  add({ key: 'glz-adit-cutter-cottage', name: 'Fault-Scarp Moonglass Cutter\'s Adit Cottage', wealth: POOR,
    types: SF, lot: [14.4, 12.2],
    bodies: [
      { id: 'adit_oct', poly: circle(4.8, 8), y: 0.36, levels: [{ h: 3.0 }], wall: 0.32, roof: 'flat',
        doors: [{ at: [0, +(4.8 * Math.cos(Math.PI / 8)).toFixed(3)], w: 1.3 }],
        program: ['cottage'] }
    ],
    note: 'compact 0.94x octagonal adit dwelling warmed by a brass samovar brazier and potch moonglass wax lanterns, holding a cholet divan, annealing coffer and opaline quern larder' });

  IX.sets.add({
    set: 'glazier',
    title: 'Glaziers (Laitwal / The Mara): Cholet Loj Halls, Moonglass Lapidaries & Vein Chanceries',
    culture: 'glazier',
    items: L
  });
})(KratorInteriors);
