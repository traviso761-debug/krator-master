/* ======================== Interior set: Iziz Vernacular, the desert tier's fixed pieces (kits/iziz-vernacular) ========================
   The rooms of the pieces the desert sheet stands beside its modular houses (IZDMOD, whose items are written from each house's
   record: extra/88s). Built 2026-12-10 for the owner's "interior implementation for all kits":
     vern_desert_post, vern_well_house   the tier's own (extra/88v-iz-desert-fixed.js)
     vern_merchant_tower, vern_shrine,   the Vernacular's (src/72-vern-civic.js); their items belong in iziz.js, but that file
     vern_shrine_small (and vern_shrine#1) reaches about 600 pages, so they wait here for the next all-builds rebuild (TODO.md)
   Local frame = the builders': origin at the plot centre on the ground, +z the front, metres; `poly` the outer face of the hollow
   body (vnBody) the builder draws, `y` its floor. A lower level's h puts the planner's next floor (y + h + 0.25) on the drawn one.
   Taken by the desert page only (build.py --desert: kit_bundle.bundle(['iziz', 'iziz-desert'])) and by the sets sheet.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const RICH = 0.8, CIVIC = 0.65;
  const L = [];
  const add = function (it) { L.push(it); return it; };

  /* the road post (88v): S 30, the corner towers 4.4 square on the corners, their doors on the yard; the toll room west of the
     gate, its door on the gate's way; three vaulted travellers' rooms on the west wall, their doors east onto the yard */
  const S = 30, TW = 4.4;
  const towers = [];
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
    const x = sx * S / 2, z = sz * S / 2;
    towers.push({ id: 'tower-' + (sz > 0 ? 's' : 'n') + (sx > 0 ? 'e' : 'w'), poly: rect(TW, TW, x, z), y: 0.05, levels: [{ h: 7.05 }], wall: 0.6, roof: 'flat',
      doors: [{ at: [x - sx * 0.6, z - sz * TW / 2], w: 1.0 }], program: [sz > 0 ? 'guard' : 'store'] });
  }
  const rooms = [0, 1, 2].map(function (i) {
    const z = -8.8 + i * 5.0, x = -S / 2 + 0.45 + 2.15;
    return { id: 'travellers' + (i + 1), poly: rect(4.3, 4.6, x, z), y: 0.05, levels: [{ h: 3.2 }], wall: 0.45, roof: 'flat',
      doors: [{ at: [x + 2.15, z], w: 0.95 }], program: ['dormitory'] };
  });
  add({ key: 'vern_desert_post', name: 'Izani road post', wealth: CIVIC, types: ['civic', 'tavern/inn', 'infrastructure'], lot: [34, 34],
    bodies: towers.concat(rooms).concat([{ id: 'toll', poly: rect(4.6, 3.8, -5.8, 12.45), y: 0.05, levels: [{ h: 3.15 }], wall: 0.5, roof: 'flat',
      doors: [{ at: [-3.5, 12.45], w: 1.0 }], program: ['guard'] }]),
    note: 'the four corner towers (guard rooms on the gate side, stores behind), the toll room by the gate and the three vaulted ' +
      'travellers\' rooms; the domed cistern is a solid drum (its stair door is shut), the caravan stalls are open' });

  /* the well house (88v): the keeper's vaulted cell west of the cistern, its door south onto the court */
  add({ key: 'vern_well_house', name: 'Izani well house (qanat cistern)', wealth: CIVIC, types: ['civic', 'infrastructure'], lot: [14, 22],
    bodies: [{ id: 'keeper', poly: rect(3.6, 4.0, -6.4, 1.6), y: 0.05, levels: [{ h: 3.0 }], wall: 0.45, roof: 'flat',
      doors: [{ at: [-6.4, 3.6], w: 0.95 }], program: ['cottage'] }],
    note: 'the keeper\'s cell; the cistern is a solid drum and dome, its portal door shut, and the qanat runs under the ground' });

  /* the merchant tower (src/72): four storeys stepping in at the front and the east side (10, 8.8, 8.2, 7.6 m) on the cornice
     bands, their backs (z -5) and west sides (x -5) on one plane since 2026-12-10, so the planner's ladders run up those walls (API.md, "The planner's
     door and stair rules"); floors at 0.55, 5.95, 10.57, 14.97, each level's h putting the next floor on the drawn one. The
     wall is the counting room's (0.48), so every storey's plan stays inside its drawn walls. The badgir head is open louvres */
  add({ key: 'vern_merchant_tower', name: 'Merchant wind-catcher tower', wealth: RICH, types: ['civic', 'single-family dwelling'], lot: [12, 12],
    residence: true, units: 1,
    bodies: [{ id: 'tower', poly: rect(10, 10), y: 0.55,
      levels: [{ h: 5.15 }, { h: 4.37, poly: rect(8.8, 8.8, -0.6, -0.6) }, { h: 4.15, poly: rect(8.2, 8.2, -0.9, -0.9) }, { h: 3.5, poly: rect(7.6, 7.6, -1.2, -1.2) }],
      wall: 0.48, roof: 'flat', doors: [{ at: [0, 5], w: 1.6 }],
      program: [['study', 'store'], ['study', 'store'], ['kitchen', 'living'], ['bedroom']] }],
    note: 'the counting room and its strongroom, the clerks\' and archive floor, the family\'s reception storey, the belvedere; the oriel and the badgir head are not planned' });

  /* the domed shrines (src/72): the cella only; the porch, the forecourt and the dome's drum are open or solid */
  const town = { name: 'Domed shrine', wealth: CIVIC, types: ['religious', 'civic'], lot: [16, 20],
    bodies: [{ id: 'cella', poly: rect(11.6, 10.6, 0, -3.1), y: 0.65, levels: [{ h: 4.8 }], wall: 0.46, roof: 'flat',
      doors: [{ at: [0, 2.2], w: 1.85 }], program: ['shrine'] }],
    note: 'the sanctuary cella; the portico and the incense forecourt are open' };
  const small = { name: 'Village domed shrine', wealth: CIVIC, types: ['religious', 'civic'], lot: [9, 12],
    bodies: [{ id: 'cella', poly: rect(6.2, 6.2, 0, -1.5), y: 0.64, levels: [{ h: 3.2 }], wall: 0.34, roof: 'flat',
      doors: [{ at: [0, 1.6], w: 1.35 }], program: ['shrine'] }],
    note: 'the cella; the incense porch is open' };
  add(Object.assign({ key: 'vern_shrine' }, town));
  add(Object.assign({ key: 'vern_shrine#1' }, small));
  add(Object.assign({ key: 'vern_shrine_small' }, small));

  IX.sets.add({ set: 'iziz-desert', title: 'Iziz Vernacular: the desert tier\'s fixed pieces', culture: 'iziz', items: L });
})(KratorInteriors);
