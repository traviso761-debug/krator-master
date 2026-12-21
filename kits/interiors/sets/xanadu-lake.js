/* ======================== Interior set: Xanadu, the lake's trades (kits/xanadu 87k) ========================
   The interior set items of the lake's trades (kits/xanadu/src/87k-xa-lake-trades.js) that hold rooms, registered as the set
   'xanadu-lake' beside the kit's own ('xanadu', sets/xanadu.js), written as that file writes the kit's (sets/README.md; the
   same local frame: origin at the plot centre on the ground, +z the front). Until Stage 8 B9 (2026-11-24; T13) this was
   kits/xanadu/src/87k1-xa-lake-rooms.js, read in place by name; a page now takes it by name through the interiors bundle
   (kit_bundle.bundle([..., 'xanadu-lake']): settlements/kirstabal and settlements/xanadu-lake, kit.json "interiorSets"). */
//   xa_serai        the four ranges, two storeys each: the gate hall through the front range (the street to the court), the
//                   common room and the kitchen beside it; the stores and the shops at the back; the stables on the sides; the
//                   travellers' dormitories and rooms above. The corner towers stay solid (each range's rooms stop short of them)
//   xa_tea_factory  the withering lofts' ground storey: the rolling and sorting floors and the store (the two lofts over it are
//                   louvred, open to the air)
//   xa_latex_house  the sealing room at the back of the court (the drying halls are open-sided sheds)
//   xa_fermentary, xa_fish_racks   open sheds and racks: nothing enclosed
// The bodies are the builders' battered blocks (xnStack, xnWall), planned INSET on the footprint every storey shares (the kit's
// xnBatterK, as sets/xanadu.js's inset() and stack(), copied here: they are that file's own), so kits/iziz-vernacular 69e6
// draws those blocks hollow. [G data]
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName['xanadu-lake']) return;
  const SH = IX.sets.shape, rect = SH.rect;
  const r3 = function (v) { return Math.round(v * 1000) / 1000; };
  const POOR = 0.2, MID = 0.5;
  const SEATS = IX.SEAT_TYPES, SURFACE = IX.SURFACE_GROUP;
  if (!IX.PROGRAMS.xa_tea_floor) {
    IX.PROGRAMS.xa_tea_floor = {
      require: [{ need: 'rolling table', types: ['workstation'], n: 1 }, { need: 'withering rack', types: ['rack', 'shelf'], n: 1 }, { need: 'tasting table', types: ['table'], n: 1 }],
      optional: [{ types: ['workstation'], max: 2 }, { types: ['rack', 'storage', 'stack', 'vessel'], max: 3 }, { types: SEATS, max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
      extra: 5
    };
    IX.KIND_ALIAS.xa_tea_floor = ['rolling hall', 'withering loft', 'tasting', 'workshop', 'shop', 'store'];
    IX.KIND_WEIGHT.xa_tea_floor = 1.6;
  }
  if (!IX.PROGRAMS.xa_lake_store) {
    IX.PROGRAMS.xa_lake_store = {
      require: [{ need: 'lake stores', types: ['storage', 'rack', 'stack', 'vessel'], n: 2 }],
      optional: [{ types: ['rack', 'storage', 'stack', 'vessel'], max: 4 }, { types: ['workstation', 'table'], max: 1 }, SURFACE],
      extra: 4
    };
    IX.KIND_ALIAS.xa_lake_store = ['smokehouse', 'fish shed', 'store', 'kitchen', 'workshop'];
    IX.KIND_WEIGHT.xa_lake_store = 1.0;
  }
  /* sets/xanadu.js batK: the top of a battered w x h x d block is k times its base */
  function batK(w, h, d) { const want = 1 - 2 * h * 0.088 / Math.min(w, d); return want > 0.94 ? 0.96 : want > 0.89 ? 0.92 : want > 0.83 ? 0.86 : 0.8; }
  /* a body planned on P = [x0, x1, z0, z1] (inside the builder's blocks), its doors moved in onto it (sets/xanadu.js inset) */
  function inset(P, id, o) {
    const w = r3(P[1] - P[0]), d = r3(P[3] - P[2]), cx = r3((P[0] + P[1]) / 2), cz = r3((P[2] + P[3]) / 2);
    const doors = (o.doors || []).map(function (D) {
      const x = D.at[0], z = D.at[1], ex = Math.min(Math.abs(x - P[0]), Math.abs(x - P[1])), ez = Math.min(Math.abs(z - P[2]), Math.abs(z - P[3]));
      const outX = x < P[0] || x > P[1], outZ = z < P[2] || z > P[3];
      const onX = outX && !outZ ? true : outZ && !outX ? false : ex < ez;
      const at = onX ? [x < cx ? P[0] : P[1], Math.max(P[2] + 0.6, Math.min(P[3] - 0.6, z))] : [Math.max(P[0] + 0.6, Math.min(P[1] - 0.6, x)), z < cz ? P[2] : P[3]];
      return Object.assign({}, D, { at: [r3(at[0]), r3(at[1])] });
    });
    return { id: id, poly: rect(w, d, cx, cz), y: o.y || 0, levels: o.hs.map(function (h) { return { h: h }; }), wall: o.wall == null ? 0.45 : o.wall,
      roof: o.roof || 'flat', doors: doors, program: o.program, inset: true };
  }
  /* a battered stack (xnStack / xnWall) of base w x d at (cx, cz), storeys hs: its top storey's footprint */
  function topOf(cx, cz, w, d, hs) { let ww = w, dd = d; hs.forEach(function (h) { const k = batK(ww, h, dd); ww *= k; dd *= k; });
    return [cx - ww / 2, cx + ww / 2, cz - dd / 2, cz + dd / 2]; }

  /* the caravanserai (87k buildXaSerai: W = D = 40, ranges R1 = 5.2 deep behind a 1.8 m open stone-arched gallery, centred
     at ±17.4, storeys 3.4 and 3.0 on a 0.35 m plinth; lengths W-3.2 = 36.8 and D-3.6 = 36.4; corner towers 5.2 m square centred
     17.5 m out, starting 14.9 m out). Front/back ranges run ±14.5 clear of towers; side ranges run ±14.5 clear of towers. */
  const SH2 = [3.4, 3.0], F = topOf(0, 17.4, 36.8, 5.2, SH2), S = topOf(17.4, 0, 5.12, 36.4, SH2);
  const front = [-14.5, 14.5, F[2], F[3]], back = [-14.5, 14.5, -F[3], -F[2]], east = [S[0], S[1], -14.5, 14.5], west = [-S[1], -S[0], -14.5, 14.5];
  const serai = [
    inset(front, 'front', { y: 0.35, hs: SH2, doors: [{ at: [0, 20], w: 3.2 }, { at: [0, 14.8], w: 3.2 }, { at: [-8, 14.8], w: 1.2 }, { at: [8, 14.8], w: 1.2 }],
      program: [['hall', 'tavern', 'kitchen'], ['dormitory', 'bedroom']] }),
    inset(back, 'back', { y: 0.35, hs: SH2, doors: [{ at: [-8, -14.8], w: 1.6 }, { at: [0, -14.8], w: 1.6 }, { at: [8, -14.8], w: 1.6 }],
      program: [['xa_lake_store', 'shop', 'store'], ['dormitory', 'dormitory']] }),
    inset(west, 'west', { y: 0.35, hs: SH2, doors: [{ at: [-14.8, -5], w: 2.4 }, { at: [-14.8, 5], w: 2.4 }], program: [['stable', 'stable'], ['bedroom', 'bedroom']] }),
    inset(east, 'east', { y: 0.35, hs: SH2, doors: [{ at: [14.8, -5], w: 2.4 }, { at: [14.8, 5], w: 2.4 }], program: [['stable', 'xa_lake_store'], ['bedroom', 'study']] })];
  IX.sets.add({ set: 'xanadu-lake', title: "Xanadu: the lake's trades (kits/xanadu 87k)", culture: 'xanadu', items: [
    { key: 'xa_serai', name: 'Caravanserai', culture: 'xanadu', wealth: MID, types: ['tavern/inn', 'market/shop'], lot: [46, 46], bodies: serai,
      note: 'the gate hall through the front range; every range opens on the court; the corner towers stay solid' },
    { key: 'xa_tea_factory', name: 'Tea factory', culture: 'xanadu', wealth: POOR, types: ['industry'], lot: [30, 28],
      bodies: [inset(topOf(0, -2, 26, 11, [3.2]), 'floor', { y: 0.35, hs: [3.2], doors: [{ at: [-8.667, 3.5], w: 2.2 }, { at: [0, 3.5], w: 2.2 }, { at: [8.667, 3.5], w: 2.2 }],
        program: ['xa_tea_floor', 'workshop', 'xa_lake_store'] })],
      note: 'the ground storey under the withering lofts; the lofts are louvred, open' },
    { key: 'xa_latex_house', name: 'Latex house', culture: 'xanadu', wealth: MID, types: ['industry', 'religious'], lot: [42, 38],
      bodies: [inset(topOf(0, -12.8, 12, 6.6, [3.4]), 'sealing', { y: 0.3, hs: [3.4], doors: [{ at: [0, -9.5], w: 1.3 }], program: ['workshop', 'xa_lake_store'] })],
      note: 'the sealing room; the drying halls are open-sided sheds round the court' },
    { key: 'xa_fermentary', name: 'Cacao fermentary', types: ['industry'], skip: 'an open shed of sweat boxes and the drying floors' },
    { key: 'xa_fish_racks', name: 'Fish racks and smokehouse', types: ['industry'], skip: 'racks in the open and a smoke hut too small to plan' }] });
})(typeof KratorInteriors === 'undefined' ? null : KratorInteriors);
