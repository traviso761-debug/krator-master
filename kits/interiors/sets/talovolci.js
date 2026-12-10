/* ======================== Interior set: Talovolci (Cloud Giants) ========================
   Highland roundhouses and moot halls of the 1.42x Cloud Giants (Spirladunon, Clivobredos,
   Godstep and Daridel): High-King's Sunwise Spiral Roundhouse & Feasting Hall, Learned-Order
   Bronze-Calendar & Torc Sanctuary, Clivobredos Scinropos Rope-Loft & Cistern Lodge,
   Godstep Volcanic Copper & Bronze Smeltery, Spirladunon Farmstead Roundhouse, Daridel
   Comandaros Barracks, and Hamlet Wattle-and-Thatch Roundhouse — sized for 2.3–2.6 m Giants
   (3.8–4.6 m eaves, 1.8–2.2 m doorways) and furnished from krator-master-furniture-talovolci.js.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const POOR = 0.28, MID = 0.56, RICH = 0.86, CIVIC = 0.80;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.talovolci) IX.CULTURE_FAMILY.talovolci = ['rustic', 'republican', 'generic', 'scrap'];

  const L = [];
  const add = function (it) { it.culture = 'talovolci'; L.push(it); return it; };

  const tlvRect = function (id, w, d, n, program, o) {
    o = o || {};
    const cx = o.cx == null ? 0 : o.cx, cz = o.cz == null ? 0 : o.cz;
    const sh = o.sh == null ? 4.0 : o.sh;
    const doorX = o.doorX == null ? 0 : o.doorX, doorW = o.doorW == null ? 1.9 : o.doorW;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 0.45 : o.G,
      levels: Array.from({ length: n }, function () { return { h: sh }; }),
      wall: o.wall == null ? 0.34 : o.wall, roof: o.roof || 'gable',
      doors: o.doors || [{ at: [cx + doorX, cz + d / 2], w: doorW }],
      program: program
    };
  };

  const tlvRound = function (id, rad, sides, sh, program, o) {
    o = o || {};
    const doorZ = +(rad * Math.cos(Math.PI / sides)).toFixed(3);
    const doorW = o.doorW == null ? 1.9 : o.doorW;
    return {
      id: id, poly: circle(rad, sides), y: o.G == null ? 0.40 : o.G,
      levels: [{ h: sh }], wall: o.wall == null ? 0.36 : o.wall, roof: o.roof || 'cone',
      doors: [{ at: [0, doorZ], w: doorW }],
      program: program
    };
  };

  add({ key: 'tlv-rix-feasting-roundhouse', name: 'Spirladunon High-Rix Feasting & Spiral Moot Roundhouse', wealth: RICH,
    types: ['civic'], residence: false, lot: [24.0, 24.0],
    bodies: [tlvRound('rix_hall', 8.6, 12, 4.6, ['hall', 'audience'], { G: 0.60, doorW: 2.2 })],
    note: 'great 17 m conical-thatch Cloud-Giant moot roundhouse holding the rix seat, 3.6 m feasting board with champion portion, bronze cauldron on chain and checked wool hangings' });

  add({ key: 'tlv-learned-order-calendar-sanctuary', name: 'Learned-Order Bronze Calendar & Torc Figure Sanctuary', wealth: CIVIC,
    types: ['religious', 'civic'], residence: false, lot: [20.0, 20.0],
    bodies: [tlvRound('calendar_shrine', 6.8, 12, 4.4, ['shrine', 'library'], { G: 0.55, doorW: 1.9 })],
    note: 'sacred oak-and-stone sanctuary housing the carved torc figure, peg-hole bronze calendar of months and iron tallow light stands' });

  add({ key: 'tlv-clivobredos-rope-lodge', name: 'Clivobredos Scinropos Rope-Loft & Cliff-Master Tavern', wealth: MID,
    types: ['tavern', 'industry'], residence: false, lot: [22.0, 17.0],
    bodies: [tlvRect('rope_lodge', 15.2, 10.8, 2, [['tavern', 'kitchen'], ['workshop', 'store']], { G: 0.50, sh: 3.9, doorW: 1.9 })],
    note: 'cliff-stair staging tavern with ale vats and ram-headed firedogs below and warp-weighted weaving and Scinropos cordage storage above' });

  add({ key: 'tlv-godstep-bronze-smeltery', name: 'Godstep Volcanic Copper & Tin-Bronze Smeltery', wealth: MID,
    types: ['industry'], residence: false, lot: [19.0, 15.0],
    bodies: [tlvRect('smeltery', 13.4, 9.6, 1, ['smithy', 'store'], { G: 0.40, sh: 4.1, doorW: 2.0 })],
    note: 'high-altitude basalt workshop smelting native Godstep copper and tin into sunwise-spiral torcs, cauldrons and La Tene arms' });

  add({ key: 'tlv-daridel-comandaros-barracks', name: 'Daridel Returning-Legion Comandaros Barracks', wealth: MID,
    types: MF, units: 2, lot: [22.0, 16.4],
    bodies: [tlvRect('barracks', 15.6, 10.6, 2, [['living', 'kitchen'], ['dormitory', 'bedroom']], { G: 0.50, sh: 3.9, doorW: 1.9 })],
    note: 'stone-and-timber Giant officer quarters displaying champion oval shields, iron-bound oak chests, box beds and hearth cauldrons' });

  add({ key: 'tlv-farmstead-roundhouse', name: 'Cloud-Forest Farmstead Roundhouse', wealth: MID,
    types: SF, lot: [21.0, 21.0],
    bodies: [tlvRound('farm_roundhouse', 7.2, 12, 4.2, ['living', 'bedroom'], { G: 0.45, doorW: 1.85 })],
    note: 'prosperous 1.42x Giant family roundhouse divided by wattle stall screens around a ram-firedog hearth, box bed, oak crock-shelf and iron-bound chest' });

  add({ key: 'tlv-hamlet-wattle-roundhouse', name: 'Highland Hamlet Wattle-and-Thatch Roundhouse', wealth: POOR,
    types: SF, lot: [18.0, 18.0],
    bodies: [tlvRound('poor_roundhouse', 5.8, 10, 3.8, ['cottage'], { G: 0.35, doorW: 1.75 })],
    note: 'humble highland Giant roundhouse with clay-kerbed hearth, curved hearth bench, log-sided straw bed, warp-weighted loom, rotary quern and wicker storage baskets' });

  IX.sets.add({
    set: 'talovolci',
    title: 'Talovolci (Cloud Giants): Roundhouses, Sunwise Spiral Moots & Clivobredos Cliff Lodges',
    culture: 'talovolci',
    items: L
  });
})(KratorInteriors);
