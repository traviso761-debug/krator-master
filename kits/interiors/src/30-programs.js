/* ======================== Room programs: what each room kind needs ========================
   The data the placer reads. Swap or extend any table here without touching the placer.

   PROGRAMS[kind] = {
     require: [{ need, types:[...], n, roles?, anchors? }]   placed FIRST, in this order (SPEC "Placement" 2). roles: only
                                           pieces of those catalog roles; anchors: only pieces with those anchors
                                           need names the slot in reports; types are catalog
                                           FURN types (kits/catalog krator-asset-engine.js FURN_TYPES)
     optional:[{ types:[...], max }]       filled after, while there is room, from the room's
                                           culture and its family only (never 'any')
              { anchor:'surface', max }    a group may filter by anchor instead of (or as well
                                           as) type: SURFACE below puts whatever the catalog has
                                           for a table, counter or shelf top into most rooms
     extra:    m2 per optional piece       wealth scales it: a rich room fills more
   }
   A candidate for either list must pass SPEC "Placement" 1: setting in {indoor, both}, rooms
   contains the kind, and it fits under the ceiling. Culture is tried in FALLBACK order.

   ROLES says where a piece of a type goes (Yuni's LAYOUT anchors, generalised):
     back    against a wall, preferring the wall farthest from the doors (Yuni 'back')
     wall    against any wall, side walls and corners first (Yuni 'left' 'right' 'corner' 'run-*')
     centre  free-standing, near the middle (Yuni 'centre'), repeated pieces on a grid ('grid')
     seat    beside a placed table, desk or counter, facing it; else against a wall
     ceiling hung from the ceiling;  surface  on a placed table, counter, shelf or desk top
   A piece's anchor overrides its type: anchor 'wall' always backs onto a wall.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SEATS = ['seating', 'bench', 'chair'];
  IX.SEAT_TYPES = SEATS;
  IX.TABLE_TYPES = ['table', 'desk', 'counter'];           /* a seat may stand in these pieces' clearance */
  IX.SURFACE_HOSTS = ['table', 'counter', 'shelf', 'desk', 'storage'];
  /* types that need no walk-up access (decor, light, partitions); everything else must be reachable */
  IX.NO_ACCESS_TYPES = ['rug', 'screen', 'lamp', 'banner', 'debris', 'planter', 'monument', 'art'];

  const SURFACE = { anchor: 'surface', max: 2 };
  IX.SURFACE_GROUP = SURFACE;
  /* roles (the catalog's `role`: FK.ROLES' role names, or a bespoke piece's own) that make a piece a
     FOOD container or an ITEM container. A require entry with `roles` takes only pieces whose role
     is listed (the adapter infers a role for harvested pieces that carry none, from their key). */
  const FOOD = ['store', 'larder', 'pantry', 'sacks', 'pots', 'crates', 'bin', 'barrel', 'basket', 'cold'];
  const ITEM = ['chest', 'cabinet', 'cupboard', 'trunk', 'locker', 'coffer', 'strongbox', 'wardrobe', 'footlocker'];
  IX.FOOD_ROLES = FOOD;
  IX.ITEM_ROLES = ITEM;
  /* a room of kind K also takes pieces whose `rooms` list any of KIND_ALIAS[K] */
  IX.KIND_ALIAS = {
    cottage: ['hall', 'bedroom', 'kitchen'],
    living: ['hall', 'kitchen'],
    dormitory: ['barracks', 'bedroom'],
    shop: ['store', 'market', 'tavern', 'hall'],
    smithy: ['workshop', 'kitchen'],
    stable: ['yard', 'store', 'roost'],
    chamber: ['hall', 'school'],
    committee: ['hall', 'study'],
    gallery: ['hall', 'antechamber', 'tavern'],
    lobby: ['antechamber', 'hall'],
    guard: ['barracks', 'antechamber', 'hall'],
    war_room: ['hall', 'study', 'barracks'],
    armoury: ['barracks', 'store', 'workshop'],
    magazine: ['store'],
    audience: ['hall', 'antechamber'],
    signals: ['study', 'workshop'],
    cell: ['bedroom', 'barracks'],
    ds_mafraj: ['living', 'hall', 'study', 'antechamber', 'court'],
    ds_tannur: ['kitchen', 'bakery', 'yard', 'cottage'],
    ds_spice_shop: ['shop', 'store', 'workshop', 'market', 'yard'],
    ds_wadi_cottage: ['cottage', 'hall', 'bedroom', 'kitchen'],
    ds_wadi_living: ['living', 'hall', 'kitchen'],
    ds_wadi_bedroom: ['bedroom', 'cottage'],
    ds_khan_dorm: ['dormitory', 'barracks', 'bedroom'],
    ds_salt_works: ['store', 'shop', 'workshop', 'market', 'yard'],
    ds_gypsum_kiln: ['workshop', 'store', 'yard'],
    mn_resin_sorting: ['workshop', 'store', 'courtyard', 'yard', 'market'],
    mn_weigh_house: ['warehouse', 'store', 'yard', 'courtyard', 'market'],
    mn_strand_shed: ['beach', 'boathouse', 'quay', 'yard', 'store'],
    gu_puna_cottage: ['cottage', 'living', 'bedroom', 'kitchen'],
    gu_bench_hall: ['hall', 'audience', 'court', 'antechamber', 'living'],
    gu_huaca_shrine: ['shrine', 'temple', 'hall', 'court', 'antechamber'],
    gu_smelter: ['smithy', 'workshop', 'store', 'yard'],
    gu_weaver_shop: ['workshop', 'shop', 'living', 'store'],
    gu_gourd_shop: ['workshop', 'study', 'shop', 'store'],
    gu_lime_works: ['workshop', 'store', 'yard'],
    gu_storehouse: ['store', 'shop', 'kitchen', 'magazine'],
    geo_assay: ['workshop', 'study', 'smithy', 'store'],
    geo_chapter: ['hall', 'audience', 'study', 'war_room', 'antechamber'],
    qb_dukhang: ['shrine', 'hall', 'audience', 'study', 'antechamber'],
    qb_hospital: ['dormitory', 'workshop', 'bedroom', 'store', 'study'],
    cy_catal_cell: ['cottage', 'living', 'bedroom', 'kitchen'],
    cy_megaron: ['hall', 'audience', 'court', 'living', 'shrine'],
    tb_ayvan: ['living', 'hall', 'court', 'study', 'antechamber'],
    pm_maloca: ['hall', 'living', 'barracks', 'shrine', 'cottage'],
    kor_tepui_cottage: ['cottage', 'living', 'bedroom', 'kitchen'],
    sh_assay: ['workshop', 'study', 'shop', 'store', 'hall'],
    an_tent_cottage: ['cottage', 'living', 'bedroom', 'kitchen', 'hall'],
    dv_darbazi_cottage: ['cottage', 'living', 'bedroom', 'kitchen', 'hall'],
    dv_supra_hall: ['hall', 'audience', 'court', 'tavern', 'living'],
    kl_karum_counting: ['study', 'shop', 'hall', 'court', 'store'],
    kl_suurgild_hall: ['hall', 'court', 'audience', 'study', 'tavern'],
    voth_throne_hall: ['audience', 'court', 'hall', 'shrine', 'antechamber'],
    voth_judgment_hall: ['court', 'hall', 'audience', 'study', 'war_room'],
    voth_hammam: ['bath', 'court', 'antechamber', 'hall'],
    voth_oubliette: ['cell', 'guard', 'barracks', 'hall'],
    voth_crypt: ['tomb', 'catacomb', 'shrine', 'hall'],
    voth_kitchen: ['kitchen', 'bakery', 'tavern', 'store'],
    voth_blitrit_dyeworks: ['workshop', 'store', 'study', 'yard'],
    swa_drum_bunkhouse: ['cottage', 'barracks', 'bedroom', 'kitchen', 'living'],
    swa_cauldron_guard: ['barracks', 'armoury', 'guard', 'hall', 'court'],
    swa_torus_cottage: ['cottage', 'living', 'bedroom', 'kitchen', 'workshop'],
    swa_torus_orchard_press: ['workshop', 'kitchen', 'tavern', 'store', 'study'],
    swa_torus_seed_vault: ['store', 'study', 'magazine', 'workshop', 'shrine'],
    et_withdrawn_cell: ['sanctuary', 'shrine', 'hall', 'antechamber', 'office'],
    et_exam_cell: ['school', 'study', 'cell', 'office'],
    et_farside_works: ['workshop', 'store', 'yard'],
    bp_exile_cottage: ['cottage', 'living', 'bedroom', 'kitchen', 'hall'],
    bp_counting_court: ['hall', 'office', 'study', 'court', 'antechamber'],
    bp_free_press: ['workshop', 'office', 'study', 'hall'],
    hy_yaodong_home: ['cottage', 'bedroom', 'living', 'hall', 'kitchen', 'storage'],
    hy_clan_hall: ['hall', 'parlour', 'office', 'sanctuary', 'shrine', 'tavern'],
    yw_cyber_clinic: ['clinic', 'lab', 'workshop', 'sanctuary', 'bath'],
    yw_hub_sanctum: ['sanctuary', 'shrine', 'office', 'hall', 'vault'],
    yw_spoke_bunk: ['cottage', 'bedroom', 'clinic', 'vault', 'living', 'kitchen', 'storage']
  };
  IX.roomKinds = function (kind) { return [kind].concat(IX.KIND_ALIAS[kind] || []); };
  /* a catalog piece's role, for the FOOD and ITEM container slots: its own `role` (FK.set() pieces and
     harvested pieces that declare one), else guessed from its key and name (harvested pieces without one) */
  IX.ROLE_GUESS = [
    [/chest|trunk|locker|coffer|strongbox|cabinet|wardrobe|press|kist|almirah|cupboard/, 'chest'],
    [/sack|grain|pot|jar|crate|barrel|bin|basket|larder|pantry|goods|stack|churn|crock/, 'store'],
    [/forge|anvil/, 'forge']
  ];
  IX.guessRole = function (A) {
    if (A.role) return A.role;
    const k = (A.key + ' ' + (A.name || '')).toLowerCase();
    for (const g of IX.ROLE_GUESS) if (g[0].test(k)) return g[1];
    return undefined;
  };

  IX.PROGRAMS = {
    hall:     { require: [{ need: 'table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }],
                optional: [{ types: ['lamp', 'brazier'], max: 2 }, { types: ['storage', 'shelf', 'rack'], max: 2 }, { types: ['vessel', 'fountain'], max: 1 }, { types: ['screen', 'statue', 'monument', 'banner'], max: 1 }, { types: ['art', 'banner'], max: 2 }, SURFACE],
                extra: 7 },
    bedroom:  { require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }],
                optional: [{ types: ['storage'], max: 1 }, { types: ['vessel'], max: 1 }, { types: ['lamp'], max: 1 }, { types: ['screen'], max: 1 }, { types: ['chair', 'desk'], max: 1 }, { types: ['art', 'banner'], max: 1 }, SURFACE],
                extra: 5 },
    kitchen:  { require: [{ need: 'hearth', types: ['stove'], n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                optional: [{ types: ['storage', 'shelf', 'rack', 'stack', 'vessel'], max: 2 }, { types: ['workstation', 'tool', 'supply'], max: 1 }, { types: ['table'], max: 1 }, SURFACE],
                extra: 5 },
    /* RESIDENCE kinds (the interiors sets, sets/README.md): every residence must hold a bed, a FOOD
       container (a store-role piece: jars, sacks, crocks, a larder) and an ITEM container (a chest-role
       piece). A one-room home is a `cottage`; a home's main room with the hearth is `living`; the
       sleeping rooms are `bedroom`s (each with a chest). KIND_ALIAS lets catalog pieces listing
       hall / kitchen / bedroom qualify for them. */
    /* the chest before the food: a food slot has compact pieces (jars, a larder) as well as wide ones (bins,
       a barrel cradle), and a small hut has room for a chest only if the food slot leaves it. The food store stands
       on the floor or hangs on a wall (anchors): IX.sets.auditResidence does not count a table-top piece (2026-11-09) */
    cottage:  { require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'hearth', types: ['stove', 'brazier'], n: 1 },
                          { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                optional: [{ types: ['table'], max: 1 }, { types: SEATS, max: 2 }, { types: ['shelf', 'rack', 'vessel'], max: 2 }, { types: ['loom', 'workstation', 'tool', 'supply'], max: 1 }, { types: ['lamp'], max: 1 }, { types: ['rug'], max: 1 }, { types: ['art', 'banner'], max: 1 }, SURFACE],
                extra: 5 },
    living:   { require: [{ need: 'hearth', types: ['stove', 'brazier'], n: 1 }, { need: 'table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 },
                          { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                optional: [{ types: ['storage', 'shelf', 'rack', 'vessel'], max: 2 }, { types: ['loom', 'workstation'], max: 1 }, { types: SEATS, max: 2 }, { types: ['lamp'], max: 1 }, { types: ['rug'], max: 1 }, { types: ['screen', 'statue', 'banner'], max: 1 }, { types: ['art', 'banner'], max: 2 }, SURFACE],
                extra: 6 },
    dormitory: { require: [{ need: 'beds', types: ['bed'], n: 2 }, { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }],
                optional: [{ types: ['bed'], max: 6 }, { types: ['storage', 'vessel'], max: 3 }, { types: ['lamp'], max: 1 }, { types: ['rack', 'shelf'], max: 1 }],
                extra: 4 },
    /* TRADE kinds: a shop's selling room and the industries */
    shop:     { require: [{ need: 'counter', types: ['counter'], n: 1 }, { need: 'goods', types: ['shelf', 'rack', 'storage', 'stack', 'vessel', 'weapon'], n: 2 }],
                optional: [{ types: ['stack'], max: 1 }, { types: ['shelf', 'rack', 'storage', 'stack', 'weapon'], max: 3 }, { types: ['table'], max: 1 }, { types: SEATS, max: 1 }, { types: ['lamp'], max: 1 }, { types: ['art', 'banner'], max: 1 }, SURFACE],
                extra: 5 },
    /* smithy and stable draw on the catalog's trade pieces (kits/catalog FK.ROLES.trade: forge, anvil,
       trough, grindstone, stall, hayrack ...), registered for the generic set every chain ends in */
    smithy:   { require: [{ need: 'forge', types: ['stove', 'workstation'], roles: ['forge', 'hearth'], n: 1 },
                          { need: 'anvil', types: ['workstation'], roles: ['anvil', 'workbench'], n: 1 }],
                optional: [{ types: ['vessel'], max: 1 }, { types: ['workstation'], max: 2 }, { types: ['rack', 'weapon'], max: 2 }, { types: ['storage', 'stack'], max: 1 }, { types: ['bench', 'chair'], max: 1 }, SURFACE],
                extra: 7 },
    stable:   { require: [{ need: 'stalls', types: ['pen'], roles: ['stall'], n: 1 }],
                optional: [{ types: ['pen'], max: 3 }, { types: ['rack'], max: 2 }, { types: ['vessel', 'storage', 'stack'], max: 2 }, { types: ['tool', 'supply'], max: 2 }],
                extra: 8 },
    tavern:   { require: [{ need: 'counter', types: ['counter'], n: 1 }, { need: 'table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }],
                optional: [{ types: ['table'], max: 2 }, { types: SEATS, max: 4 }, { types: ['storage', 'stack', 'rack', 'vessel'], max: 2 }, { types: ['lamp', 'brazier'], max: 2 }, { types: ['art', 'banner'], max: 1 }, SURFACE],
                extra: 6 },
    workshop: { require: [{ need: 'workstation', types: ['workstation', 'loom'], n: 1 }],
                optional: [{ types: ['workstation', 'loom'], max: 2 }, { types: ['rack', 'shelf', 'storage', 'stack', 'vessel'], max: 2 }, { types: ['tool', 'supply'], max: 2 }, { types: ['chair', 'bench'], max: 1 }, SURFACE],
                extra: 8 },
    store:    { require: [{ need: 'storage', types: ['storage', 'shelf', 'stack'], n: 2 }],
                optional: [{ types: ['storage', 'shelf', 'stack', 'rack', 'vessel'], max: 3 }, { types: ['loom', 'workstation', 'tool', 'supply'], max: 2 }, SURFACE],
                extra: 4 },
    shrine:   { require: [{ need: 'altar', types: ['altar', 'shrine'], n: 1 }],
                optional: [{ types: ['desk', 'board'], max: 1 }, { types: ['lamp', 'brazier'], max: 2 }, { types: ['statue', 'monument', 'vessel', 'banner'], max: 2 }, { types: ['art', 'banner'], max: 2 }, SURFACE],
                extra: 8 },
    study:    { require: [{ need: 'desk', types: ['desk'], n: 1 }, { need: 'seat', types: ['chair'], n: 1 }],
                optional: [{ types: ['shelf', 'statue', 'monument', 'board', 'table', 'workstation'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
                extra: 6 },
    library:  { require: [{ need: 'shelves', types: ['shelf'], n: 2 }, { need: 'reading', types: ['table', 'desk'], n: 1 }],
                optional: [{ types: ['shelf', 'board'], max: 3 }, { types: ['desk', 'statue', 'monument', 'ladder'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
                extra: 6 },
    school:   { require: [{ need: 'desks', types: ['desk'], n: 2 }, { need: 'board', types: ['board'], n: 1 }],
                optional: [{ types: ['desk', 'workstation'], max: 4 }, { types: ['chair', 'rack'], max: 2 }],
                extra: 4 },
    barracks: { require: [{ need: 'beds', types: ['bed'], n: 2 }, { need: 'rack', types: ['rack', 'weapon'], n: 1 }],
                optional: [{ types: ['bed'], max: 4 }, { types: ['storage', 'rack', 'art', 'banner'], max: 2 }],
                extra: 4 },
    antechamber: { require: [], optional: [{ types: ['lamp', 'bench', 'screen'], max: 3 }, { types: ['vessel', 'fountain', 'storage', 'stack', 'rack'], max: 2 }, { types: ['art', 'banner', 'statue', 'monument', 'shrine'], max: 2 }], extra: 6 },
    /* a bath (2026-11-03, the catalog's Ancients' bath fixtures; here since 2026-11-08): a tub or a shower, a toilet and a
       basin, the big piece first (the placer reorders a slot that finds no fit), then a towel rail, a mirror and a bench
       while there is room (one optional piece per 1.5 m2 at wealth 0.5) */
    bath:     { require: [{ need: 'bath or shower', types: ['vessel'], roles: ['bathtub', 'shower'], n: 1 },
                          { need: 'toilet', types: ['vessel'], roles: ['toilet'], n: 1 },
                          { need: 'basin', types: ['vessel'], roles: ['washbasin'], n: 1 }],
                optional: [{ types: ['rack'], max: 1 }, { types: ['art'], max: 1 }, { types: ['bench'], max: 1 }],
                extra: 1.5 },
    /* the Republic's great buildings (2026-11-09: the Hall of the Republic and the Fortress; their blueprints are
       kits/highlands/hall/BLUEPRINT.md and kits/highlands/fortress/BLUEPRINT.md; registered in sets/highlands.js until
       2026-11-10). Each takes the pieces of the older kinds it aliases; the seating of the Assembly, the Speaker's chair
       and the war room's map table are the builders' own placements (FURNISH), so a kind here asks only for what the
       placer can find in the catalog */
    chamber:  { require: [], optional: [{ types: ['banner', 'art', 'statue'], max: 4 }, { types: ['lamp'], max: 4 }], extra: 40 },
    committee: { require: [{ need: 'table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 4 }], optional: [{ types: ['shelf', 'storage', 'board'], max: 2 }, { types: ['banner', 'art', 'lamp'], max: 2 }, SURFACE], extra: 5 },
    gallery:  { require: [{ need: 'benches', types: ['bench', 'seating'], n: 2 }], optional: [{ types: ['bench', 'seating', 'chair'], max: 8 }, { types: ['lamp'], max: 2 }], extra: 3 },
    lobby:    { require: [], optional: [{ types: ['bench', 'seating'], max: 3 }, { types: ['lamp', 'banner', 'art', 'statue'], max: 3 }, { types: ['rack'], max: 1 }], extra: 8 },
    guard:    { require: [{ need: 'rack', types: ['rack', 'weapon'], n: 1 }, { need: 'seats', types: SEATS, n: 1 }], optional: [{ types: ['table'], max: 1 }, { types: ['storage', 'bed'], max: 2 }, { types: ['lamp'], max: 1 }], extra: 6 },
    war_room: { require: [{ need: 'table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }], optional: [{ types: ['board', 'shelf', 'storage', 'desk'], max: 4 }, { types: ['banner', 'art', 'lamp'], max: 2 }, SURFACE], extra: 5 },
    armoury:  { require: [{ need: 'racks', types: ['rack', 'weapon'], n: 2 }], optional: [{ types: ['rack', 'weapon', 'storage'], max: 6 }], extra: 3 },
    magazine: { require: [{ need: 'stores', types: ['storage', 'stack'], n: 2 }], optional: [{ types: ['storage', 'stack', 'rack'], max: 8 }], extra: 2.5 },
    audience: { require: [{ need: 'seat of state', types: ['seating', 'chair'], n: 1 }], optional: [{ types: ['seating', 'bench', 'chair'], max: 6 }, { types: ['rug', 'banner', 'art', 'statue', 'screen'], max: 4 }, { types: ['lamp'], max: 2 }, { types: ['table'], max: 1 }], extra: 6 },
    signals:  { require: [{ need: 'desk', types: ['desk', 'table'], n: 1 }], optional: [{ types: ['board', 'shelf', 'storage', 'chair'], max: 4 }, SURFACE], extra: 5 },
    cell:     { require: [{ need: 'bed', types: ['bed'], n: 1 }], optional: [{ types: ['storage'], max: 1 }], extra: 6 },
    /* Dasri, Esper Catch-Bowl oases & Solta salt/gypsum works (kits/dasri, sets/dasri.js) */
    ds_mafraj:       { require: [{ need: 'diwan', types: ['seating'], n: 2 }, { need: 'qishr hearth', types: ['brazier', 'stove'], n: 1 }, { need: 'cupboard', types: ['storage'], roles: ITEM, n: 1 }],
                       optional: [{ types: ['table'], max: 2 }, { types: SEATS, max: 3 }, { types: ['vessel'], max: 1 }, { types: ['rug', 'banner', 'art'], max: 2 }, { types: ['lamp'], max: 2 }, SURFACE],
                       extra: 5 },
    ds_tannur:       { require: [{ need: 'tannur oven', types: ['stove'], n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                       optional: [{ types: ['storage', 'shelf', 'rack', 'stack', 'vessel'], max: 3 }, { types: ['workstation', 'tool', 'supply'], max: 1 }, { types: ['table'], max: 1 }, SURFACE],
                       extra: 5 },
    ds_spice_shop:   { require: [{ need: 'scales and sorting', types: ['workstation'], n: 2 }, { need: 'goods', types: ['storage', 'shelf', 'stack', 'vessel'], n: 1 }],
                       optional: [{ types: ['counter', 'table'], max: 1 }, { types: ['storage', 'shelf', 'stack', 'rack', 'vessel'], max: 3 }, { types: ['tool', 'supply'], max: 2 }, { types: SEATS, max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
                       extra: 5 },
    ds_wadi_cottage: { require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'hearth', types: ['stove', 'brazier'], n: 1 },
                                 { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                       optional: [{ types: ['vessel'], max: 2 }, { types: ['storage', 'stack'], max: 2 }, { types: ['loom', 'workstation', 'tool', 'supply'], max: 2 }, { types: SEATS, max: 2 }, { types: ['table'], max: 1 }, { types: ['rug', 'art', 'banner'], max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
                       extra: 4.5 },
    ds_wadi_living:  { require: [{ need: 'hearth', types: ['brazier', 'stove'], n: 1 }, { need: 'table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 },
                                 { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                       optional: [{ types: ['vessel', 'storage', 'shelf', 'rack'], max: 2 }, { types: ['loom', 'workstation'], max: 1 }, { types: SEATS, max: 2 }, { types: ['rug', 'banner', 'art'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
                       extra: 5 },
    ds_wadi_bedroom: { require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }],
                       optional: [{ types: ['storage', 'vessel'], max: 2 }, { types: ['rug', 'art', 'banner'], max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
                       extra: 4.5 },
    ds_khan_dorm:    { require: [{ need: 'khan bunks', types: ['bed'], n: 2 }, { need: 'traveller chest', types: ['storage'], roles: ITEM, n: 1 }],
                       optional: [{ types: ['bed'], max: 4 }, { types: ['storage', 'vessel', 'stack'], max: 3 }, { types: ['lamp'], max: 1 }],
                       extra: 4 },
    ds_salt_works:   { require: [{ need: 'salt scale', types: ['workstation'], n: 1 }, { need: 'salt bales and blocks', types: ['storage', 'stack', 'vessel'], n: 2 }],
                       optional: [{ types: ['tool', 'supply'], max: 3 }, { types: ['storage', 'stack', 'vessel'], max: 4 }, { types: ['workstation'], max: 1 }, SURFACE],
                       extra: 4 },
    ds_gypsum_kiln:  { require: [{ need: 'gypsum mill', types: ['workstation', 'loom'], n: 1 }, { need: 'plaster sacks', types: ['storage', 'stack'], n: 1 }],
                       optional: [{ types: ['tool', 'supply'], max: 2 }, { types: ['storage', 'stack', 'vessel'], max: 3 }, { types: ['workstation'], max: 1 }, SURFACE],
                       extra: 4.5 },
    /* Mantis & Resinmonger Estates (settlements/mantis/PLAN.md) */
    mn_resin_sorting: { require: [{ need: 'sorting mats and scales', types: ['workstation'], n: 2 }, { need: 'resin stores', types: ['storage', 'stack', 'supply', 'vessel'], n: 2 }],
                        optional: [{ types: ['workstation'], max: 2 }, { types: ['storage', 'stack', 'supply', 'vessel'], max: 3 }, { types: SEATS, max: 1 }, SURFACE],
                        extra: 5 },
    mn_weigh_house:   { require: [{ need: 'steelyard weigh beam', types: ['workstation'], n: 1 }, { need: 'strongbox and sacks', types: ['storage', 'stack', 'supply'], n: 2 }],
                        optional: [{ types: ['desk', 'table', 'counter'], max: 1 }, { types: SEATS, max: 2 }, { types: ['board', 'lamp'], max: 2 }, SURFACE],
                        extra: 6 },
    mn_strand_shed:   { require: [{ need: 'drying frames and mats', types: ['rack', 'workstation'], n: 2 }],
                        optional: [{ types: ['vessel', 'supply', 'storage'], max: 3 }, { types: ['rack', 'workstation'], max: 2 }],
                        extra: 7 },
    /* Guari of Tiguantin (kits/guari, sets/guari.js) */
    gu_puna_cottage: { require: [{ need: 'sleeping dais', types: ['bed'], n: 1 }, { need: 'hearth', types: ['stove', 'brazier'], n: 1 },
                                 { need: 'wall niche or chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'chuno or water store', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                       optional: [{ types: ['workstation'], max: 1 }, { types: ['loom'], max: 1 }, { types: ['vessel', 'stack', 'storage'], max: 2 }, { types: SEATS, max: 2 }, { types: ['table'], max: 1 }, SURFACE],
                       extra: 4.5 },
    gu_bench_hall:   { require: [{ need: 'bench-throne', types: ['seating'], roles: ['throne'], n: 1 }, { need: 'lineage benches', types: ['bench', 'seating'], n: 2 }, { need: 'goblet stand or shrine', types: ['shrine', 'altar'], n: 1 }],
                       optional: [{ types: ['table'], max: 2 }, { types: ['bench', 'seating'], max: 4 }, { types: ['storage'], max: 2 }, { types: ['vessel'], max: 2 }, { types: ['monument', 'statue', 'banner', 'art'], max: 2 }, { types: ['brazier', 'lamp'], max: 2 }, SURFACE],
                       extra: 5.5 },
    gu_huaca_shrine: { require: [{ need: 'offering altar', types: ['altar'], n: 1 }, { need: 'sacred goblet stand', types: ['shrine'], n: 1 }, { need: 'apu cairn', types: ['monument', 'statue'], n: 1 }],
                       optional: [{ types: ['bench', 'seating'], max: 2 }, { types: ['storage', 'vessel'], max: 2 }, { types: ['brazier', 'lamp'], max: 2 }, SURFACE],
                       extra: 6.0 },
    gu_smelter:      { require: [{ need: 'huayra blowpipe furnace', types: ['stove'], roles: ['forge', 'hearth'], n: 1 }, { need: 'anvil-stone', types: ['workstation'], roles: ['anvil', 'workbench'], n: 1 }],
                       optional: [{ types: ['stove', 'workstation'], max: 2 }, { types: ['vessel', 'storage', 'stack'], max: 2 }, { types: SEATS, max: 1 }, SURFACE],
                       extra: 5.5 },
    gu_weaver_shop:  { require: [{ need: 'weaving and dye vats', types: ['loom'], n: 1 }, { need: 'cloth and yarn storage', types: ['storage', 'stack'], n: 1 }],
                       optional: [{ types: ['loom', 'workstation'], max: 2 }, { types: ['vessel', 'storage', 'stack'], max: 2 }, { types: ['table', 'counter'], max: 1 }, { types: SEATS, max: 2 }, SURFACE],
                       extra: 5.0 },
    gu_gourd_shop:   { require: [{ need: 'gourd pyrography bench', types: ['workstation'], roles: ['workbench'], n: 1 }, { need: 'stone pigment mortar', types: ['workstation'], n: 1 }],
                       optional: [{ types: ['storage', 'shelf', 'vessel'], max: 3 }, { types: ['table', 'counter'], max: 1 }, { types: SEATS, max: 1 }, SURFACE],
                       extra: 5.0 },
    gu_lime_works:   { require: [{ need: 'slaked-lime trough', types: ['workstation'], n: 1 }, { need: 'mineral stores', types: ['storage', 'stack', 'vessel'], n: 1 }],
                       optional: [{ types: ['workstation'], max: 2 }, { types: ['vessel', 'storage', 'stack'], max: 3 }, SURFACE],
                       extra: 5.0 },
    gu_storehouse:   { require: [{ need: 'honey jar rack', types: ['storage'], roles: FOOD, n: 1 }, { need: 'chuno mat', types: ['stack'], roles: FOOD, n: 1 }],
                       optional: [{ types: ['vessel', 'storage', 'stack'], max: 4 }, { types: ['workstation'], max: 1 }, SURFACE],
                       extra: 4.0 },
    /* Geomancers & Qiblai (sets/locus.js, sets/qiblai.js) */
    geo_assay:   { require: [{ need: 'assay or still station', types: ['workstation'], n: 1 }, { need: 'cores or reagents', types: ['shelf', 'storage', 'vessel'], n: 1 }],
                   optional: [{ types: ['workstation', 'desk', 'table'], max: 2 }, { types: ['shelf', 'storage', 'vessel'], max: 3 }, { types: ['lamp', 'monument', 'banner'], max: 2 }, SURFACE],
                   extra: 5.5 },
    geo_chapter: { require: [{ need: 'strata table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }],
                   optional: [{ types: ['shrine', 'monument'], max: 2 }, { types: ['shelf', 'storage', 'desk'], max: 2 }, { types: ['banner', 'lamp'], max: 2 }, SURFACE],
                   extra: 6.5 },
    qb_dukhang:  { require: [{ need: 'altar or prayer wheels', types: ['altar', 'shrine'], n: 1 }, { need: 'seat or benches', types: SEATS, n: 2 }],
                   optional: [{ types: ['desk', 'board'], max: 2 }, { types: ['shrine', 'altar', 'monument', 'vessel'], max: 2 }, { types: ['banner', 'lamp'], max: 3 }, SURFACE],
                   extra: 6.5 },
    qb_hospital: { require: [{ need: 'ward beds', types: ['bed'], n: 2 }, { need: 'apothecary rack or chest', types: ['rack', 'storage'], n: 1 }],
                   optional: [{ types: ['bed'], max: 4 }, { types: ['rack', 'storage', 'vessel', 'workstation'], max: 3 }, { types: ['desk', 'lamp'], max: 2 }, SURFACE],
                   extra: 4.5 },
    /* Coyote Canyon, Tabisti, Painted Men & Korona/Silkhead (sets/coyote.js, sets/tabisti.js, sets/painted-men.js, sets/korona.js) */
    cy_catal_cell: { require: [{ need: 'curled bed', types: ['bed'], n: 1 }, { need: 'hooded hearth', types: ['stove', 'brazier'], n: 1 },
                               { need: 'coffer or chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'grain bin or jars', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                     optional: [{ types: ['ladder'], max: 1 }, { types: ['bench', 'seating', 'chair'], max: 2 }, { types: ['loom', 'workstation'], max: 1 }, { types: ['shelf', 'rack', 'shrine'], max: 2 }, { types: ['rug', 'banner'], max: 2 }, SURFACE],
                     extra: 4.5 },
    cy_megaron:    { require: [{ need: 'round hearth or brazier', types: ['stove', 'brazier'], n: 1 }, { need: 'throne or benches', types: SEATS, n: 2 }],
                     optional: [{ types: ['table'], max: 2 }, { types: SEATS, max: 4 }, { types: ['shrine', 'altar', 'monument'], max: 2 }, { types: ['storage', 'vessel'], max: 2 }, { types: ['rug', 'banner', 'lamp'], max: 3 }, SURFACE],
                     extra: 6.0 },
    tb_ayvan:      { require: [{ need: 'ustun diwan', types: SEATS, n: 2 }, { need: 'kundal low table', types: ['table'], n: 1 }, { need: 'samovar or lamp', types: ['brazier', 'lamp'], n: 1 }],
                     optional: [{ types: ['fountain', 'vessel'], max: 1 }, { types: ['storage', 'shelf', 'screen'], max: 2 }, { types: ['rug', 'banner', 'lamp'], max: 3 }, SURFACE],
                     extra: 5.5 },
    pm_maloca:     { require: [{ need: 'smudge hearth', types: ['stove', 'brazier'], n: 1 }, { need: 'clan benches', types: SEATS, n: 2 }],
                     optional: [{ types: ['rack', 'weapon'], max: 2 }, { types: ['shrine', 'statue', 'screen', 'art'], max: 2 }, { types: ['storage', 'vessel', 'workstation'], max: 2 }, { types: ['rug', 'lamp'], max: 2 }, SURFACE],
                     extra: 5.5 },
    kor_tepui_cottage: { require: [{ need: 'basket couch or bed', types: ['bed'], n: 1 }, { need: 'roaster or peat stove', types: ['stove', 'brazier'], n: 1 },
                                   { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'drying frame or food store', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                         optional: [{ types: ['workstation', 'chair', 'bench'], max: 2 }, { types: ['lamp', 'shrine'], max: 2 }, { types: ['rug'], max: 1 }, SURFACE],
                         extra: 4.5 },
    sh_assay:      { require: [{ need: 'inspection table or tally desk', types: ['table', 'desk', 'workstation'], n: 1 }, { need: 'silk bales or winch baskets', types: ['storage', 'shelf', 'loom'], n: 1 }],
                     optional: [{ types: ['loom', 'workstation', 'stove'], max: 2 }, { types: ['shrine', 'monument', 'desk'], max: 2 }, { types: SEATS, max: 2 }, { types: ['lamp', 'banner'], max: 2 }, SURFACE],
                     extra: 5.5 },
    /* Ash Nomads, Dzagh-Vardzi & Kulanewa Free-Towns (sets/ashnomad.js, sets/dzagh-vardzi.js, sets/kulanewa.js) */
    an_tent_cottage: { require: [{ need: 'pallet bed', types: ['bed'], n: 1 }, { need: 'fire-box or fire-bowl', types: ['stove', 'brazier'], n: 1 },
                                 { need: 'chitin chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'saddle-bags or jars', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                       optional: [{ types: ['screen', 'rug'], max: 2 }, { types: ['table'], max: 1 }, { types: SEATS, max: 2 }, { types: ['lamp', 'banner', 'art'], max: 2 }, SURFACE],
                       extra: 5.0 },
    dv_darbazi_cottage: { require: [{ need: 'walnut bed', types: ['bed'], n: 1 }, { need: 'ablaq hearth', types: ['stove', 'brazier'], n: 1 },
                                    { need: 'kidobani dowry chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'qvevri or grain store', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                          optional: [{ types: ['table'], max: 1 }, { types: SEATS, max: 2 }, { types: ['loom', 'workstation', 'rack'], max: 2 }, { types: ['rug', 'banner', 'art', 'lamp'], max: 2 }, SURFACE],
                          extra: 5.0 },
    dv_supra_hall:   { require: [{ need: 'supra feast table', types: ['table'], n: 1 }, { need: 'feast seats', types: SEATS, n: 2 }],
                       optional: [{ types: ['stove', 'brazier'], max: 1 }, { types: ['rack', 'vessel', 'monument', 'shrine'], max: 3 }, { types: ['rug', 'banner', 'art', 'lamp'], max: 3 }, SURFACE],
                       extra: 5.5 },
    kl_karum_counting: { require: [{ need: 'counting table or desk', types: ['table', 'desk', 'counter'], n: 1 }, { need: 'ampala pigeonholes or chest', types: ['shelf', 'storage'], n: 1 }],
                         optional: [{ types: SEATS, max: 2 }, { types: ['shelf', 'storage', 'board', 'screen'], max: 3 }, { types: ['lamp', 'brazier', 'banner', 'art'], max: 2 }, SURFACE],
                         extra: 5.5 },
    kl_suurgild_hall:  { require: [{ need: 'covenant table', types: ['table'], n: 1 }, { need: 'guild seats', types: SEATS, n: 2 }],
                         optional: [{ types: ['monument', 'shrine', 'screen', 'brazier'], max: 3 }, { types: ['shelf', 'storage', 'desk'], max: 2 }, { types: ['rug', 'banner', 'art', 'lamp'], max: 3 }, SURFACE],
                         extra: 6.0 },
    /* Voth Empire, Shim Dyeworks & SW Arcologies (Drum Vinvolk / Torus Rinkvolk) */
    voth_throne_hall:    { require: [{ need: 'Throne of the Sun or palanquin', types: ['seating'], roles: ['throne'], n: 1 },
                                     { need: 'Sun altar or Golden Staff', types: ['altar', 'shrine'], n: 1 }],
                           optional: [{ types: ['seating', 'bench', 'chair'], max: 4 }, { types: ['monument', 'statue'], max: 2 }, { types: ['tool'], max: 1 },
                                      { types: ['planter', 'fountain'], max: 2 }, { types: ['rack', 'screen', 'rug', 'banner', 'art', 'lamp', 'brazier'], max: 4 }, SURFACE],
                           extra: 6.0 },
    voth_judgment_hall:  { require: [{ need: 'magistrate dais or lectern', types: ['desk'], n: 2 }, { need: 'war-map table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }],
                           optional: [{ types: ['monument', 'storage', 'shelf', 'planter'], max: 3 }, { types: ['banner', 'art', 'lamp', 'brazier'], max: 3 }, SURFACE],
                           extra: 5.5 },
    voth_hammam:         { require: [{ need: 'hammam plunge pool', types: ['vessel'], roles: ['bathtub'], n: 1 },
                                     { need: 'heated marble slab', types: ['bench'], n: 1 },
                                     { need: 'wall fountain or washbasin', types: ['fountain', 'vessel'], roles: ['toilet', 'washbasin'], n: 2 }],
                           optional: [{ types: ['stove'], max: 1 }, { types: ['rack'], max: 2 }, { types: ['planter', 'lamp', 'art'], max: 2 }],
                           extra: 4.0 },
    voth_oubliette:      { require: [{ need: 'oubliette pit grate', types: ['well'], n: 1 }, { need: 'wall manacles', types: ['rack'], roles: ['manacles'], n: 1 },
                                     { need: 'cell grate screen', types: ['screen'], n: 1 }],
                           optional: [{ types: ['bed'], max: 2 }, { types: ['rack', 'weapon', 'storage'], max: 2 }, { types: ['lamp', 'brazier'], max: 1 }],
                           extra: 5.0 },
    voth_crypt:          { require: [{ need: 'stone sarcophagus', types: ['tomb'], n: 1 }, { need: 'ossuary niches', types: ['shelf'], n: 1 }],
                           optional: [{ types: ['shrine', 'altar'], max: 2 }, { types: ['vessel', 'brazier', 'lamp', 'banner'], max: 3 }],
                           extra: 5.5 },
    voth_kitchen:        { require: [{ need: 'oven, cauldron or turnspit', types: ['stove'], n: 2 },
                                     { need: 'ice box or larder', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                           optional: [{ types: ['stove', 'vessel', 'rack', 'storage', 'table', 'tool'], max: 4 }, { types: SEATS, max: 2 }, SURFACE],
                           extra: 5.0 },
    voth_blitrit_dyeworks: { require: [{ need: 'Blitrit dye vat or reed press', types: ['workstation'], roles: ['vat', 'press'], n: 2 },
                                       { need: 'drying rack', types: ['rack'], n: 1 }],
                             optional: [{ types: ['stove', 'loom', 'workstation', 'storage', 'vessel', 'stack'], max: 4 }, { types: SEATS, max: 1 }, SURFACE],
                             extra: 5.0 },
    swa_drum_bunkhouse:  { require: [{ need: 'Horton bracket bunk', types: ['bed'], n: 1 }, { need: 'hearth or brazier', types: ['stove', 'brazier'], n: 1 },
                                     { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'cave-mushroom larder', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                           optional: [{ types: ['bench', 'seating', 'chair'], max: 2 }, { types: ['rack', 'weapon'], max: 2 }, { types: ['table'], max: 1 }, { types: ['lamp', 'banner'], max: 2 }, SURFACE],
                           extra: 4.5 },
    swa_cauldron_guard:  { require: [{ need: 'Cauldron weapon racks', types: ['rack', 'weapon'], n: 2 }, { need: 'spool benches', types: ['bench', 'seating'], n: 2 }],
                           optional: [{ types: ['bed'], max: 3 }, { types: ['table', 'storage', 'stack'], max: 2 }, { types: ['lamp', 'brazier', 'banner'], max: 2 }, SURFACE],
                           extra: 4.5 },
    swa_torus_cottage:   { require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'Forest-Ring shrine hearth', types: ['stove', 'brazier'], n: 1 },
                                     { need: 'seed vault ark', types: ['storage'], roles: ITEM, n: 1 }, { need: 'food store', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                           optional: [{ types: ['workstation'], max: 1 }, { types: ['table'], max: 1 }, { types: SEATS, max: 2 }, { types: ['lamp', 'rug', 'planter'], max: 2 }, SURFACE],
                           extra: 4.5 },
    swa_torus_orchard_press: { require: [{ need: 'fruitvine cider press', types: ['workstation'], roles: ['press'], n: 1 },
                                         { need: 'scion grafting table', types: ['workstation'], roles: ['workbench'], n: 1 }],
                               optional: [{ types: ['stove'], max: 1 }, { types: ['storage', 'vessel', 'stack', 'rack'], max: 3 }, { types: ['table', 'counter'], max: 1 }, { types: SEATS, max: 2 }, SURFACE],
                               extra: 5.0 },
    swa_torus_seed_vault: { require: [{ need: 'seed vault ark', types: ['storage'], roles: ['chest'], n: 1 },
                                      { need: 'grafting table', types: ['workstation'], n: 1 }],
                            optional: [{ types: ['storage', 'shelf', 'vessel', 'stack'], max: 3 }, { types: ['stove', 'shrine'], max: 1 }, { types: SEATS, max: 1 }, SURFACE],
                            extra: 4.5 },
    /* Eternal State, Battered Isle, Hayrant & Yusar/Wheel (sets/eternian.js, sets/hayrant.js, sets/yusar-wheel.js) */
    et_withdrawn_cell: { require: [{ need: 'proxy screen or talking-head niche', types: ['screen', 'shrine'], n: 1 },
                                   { need: 'censorate chair or bench', types: SEATS, n: 1 }],
                         optional: [{ types: ['shrine', 'altar', 'monument', 'storage'], max: 3 }, { types: ['lamp', 'brazier', 'desk'], max: 2 }, SURFACE],
                         extra: 6.0 },
    et_exam_cell:      { require: [{ need: 'examination desk', types: ['desk'], n: 1 }],
                         optional: [{ types: SEATS, max: 1 }, { types: ['lamp', 'vessel', 'storage'], max: 1 }, SURFACE],
                         extra: 5.0 },
    et_farside_works:  { require: [{ need: 'coral-lime trough or kelp/pot works', types: ['workstation', 'stack', 'rack'], n: 1 }],
                         optional: [{ types: ['stack', 'rack', 'storage', 'vessel'], max: 3 }, { types: SEATS, max: 1 }, SURFACE],
                         extra: 5.0 },
    bp_exile_cottage:  { require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'bare-lintel hearth', types: ['stove', 'brazier'], n: 1 },
                                   { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                         optional: [{ types: ['workstation', 'table'], max: 1 }, { types: SEATS, max: 2 }, { types: ['shrine', 'lamp'], max: 2 }, SURFACE],
                         extra: 4.8 },
    bp_counting_court: { require: [{ need: 'Nine-Hull chart table or tally desk', types: ['table', 'desk'], n: 1 },
                                   { need: 'open-eye figurehead or lye basin', types: ['shrine', 'workstation'], n: 1 },
                                   { need: 'seats', types: SEATS, n: 2 }],
                         optional: [{ types: ['storage', 'shelf', 'rack'], max: 2 }, { types: ['lamp', 'brazier'], max: 2 }, SURFACE],
                         extra: 5.5 },
    bp_free_press:     { require: [{ need: 'contraband Latin block press', types: ['workstation'], n: 1 },
                                   { need: 'broadsheet table or storage', types: ['table', 'desk', 'storage'], n: 1 }],
                         optional: [{ types: ['workstation', 'rack', 'storage'], max: 2 }, { types: SEATS, max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
                         extra: 5.0 },
    hy_yaodong_home:   { require: [{ need: 'kang or cruck bed', types: ['bed'], n: 1 }, { need: 'irori hearth', types: ['stove', 'brazier'], n: 1 },
                                   { need: 'formline chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'kaen jar or grain store', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                         optional: [{ types: ['table'], max: 1 }, { types: SEATS, max: 2 }, { types: ['shrine', 'loom', 'rack'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
                         extra: 4.8 },
    hy_clan_hall:      { require: [{ need: 'larch feast table or irori hearth', types: ['table', 'stove'], n: 1 },
                                   { need: 'elder dais or yak-pelt mats', types: SEATS, n: 2 },
                                   { need: 'Sutar-Pira totem or seismic chimes', types: ['shrine'], n: 1 }],
                         optional: [{ types: ['table', 'stove'], max: 2 }, { types: SEATS, max: 4 }, { types: ['storage', 'vessel', 'rack'], max: 2 }, { types: ['lamp', 'brazier'], max: 2 }, SURFACE],
                         extra: 5.5 },
    yw_cyber_clinic:   { require: [{ need: 'cyber-surgical chair or biogel vat', types: ['workstation'], n: 2 },
                                   { need: 'porcelain chassis rack or lead baffle', types: ['rack', 'screen'], n: 1 }],
                         optional: [{ types: ['bed', 'storage', 'desk'], max: 2 }, { types: SEATS, max: 1 }, { types: ['board', 'lamp'], max: 2 }, SURFACE],
                         extra: 5.5 },
    yw_hub_sanctum:    { require: [{ need: 'phylactery plinth or Faraday shrine', types: ['altar', 'shrine'], n: 1 },
                                   { need: 'neural busbar console', types: ['desk'], n: 1 }],
                         optional: [{ types: ['rack', 'screen', 'storage', 'board'], max: 3 }, { types: ['bed', 'workstation'], max: 1 }, { types: SEATS, max: 2 }, SURFACE],
                         extra: 6.0 },
    yw_spoke_bunk:     { require: [{ need: 'cryo sarcophagus or bunk', types: ['bed'], n: 1 }, { need: 'heater or brazier', types: ['stove', 'brazier'], n: 1 },
                                   { need: 'locker or cage', types: ['storage'], roles: ITEM, n: 1 }, { need: 'ration store', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
                         optional: [{ types: ['rack', 'screen', 'desk', 'workstation'], max: 2 }, { types: SEATS, max: 2 }, { types: ['board', 'lamp'], max: 2 }, SURFACE],
                         extra: 5.0 }
  };
  /* how big a room of each kind wants to be, relative to the others (the planner's area split) */
  IX.KIND_WEIGHT = { hall: 1.6, tavern: 2.2, shrine: 1.4, workshop: 1.6, library: 1.5, school: 1.6, barracks: 1.6,
    kitchen: 1.0, bedroom: 1.0, study: 0.9, store: 0.7, antechamber: 0.6,
    cottage: 1.4, living: 1.6, dormitory: 1.8, shop: 1.6, smithy: 1.8, stable: 1.8, bath: 0.5,
    chamber: 4, committee: 1.4, gallery: 1.2, lobby: 0.8, guard: 1, war_room: 1.6, armoury: 1, magazine: 1, audience: 1.6, signals: 1, cell: 0.5,
    ds_mafraj: 1.6, ds_tannur: 1.2, ds_spice_shop: 1.5, ds_wadi_cottage: 1.4, ds_wadi_living: 1.6, ds_wadi_bedroom: 1.0,
    ds_khan_dorm: 1.8, ds_salt_works: 1.6, ds_gypsum_kiln: 1.5,
    mn_resin_sorting: 1.6, mn_weigh_house: 1.7, mn_strand_shed: 1.6,
    gu_puna_cottage: 1.4, gu_bench_hall: 2.0, gu_huaca_shrine: 1.8, gu_smelter: 1.7,
    gu_weaver_shop: 1.6, gu_gourd_shop: 1.5, gu_lime_works: 1.5, gu_storehouse: 1.5,
    geo_assay: 1.6, geo_chapter: 2.0, qb_dukhang: 2.0, qb_hospital: 1.9,
    cy_catal_cell: 1.5, cy_megaron: 2.0, tb_ayvan: 1.8, pm_maloca: 2.0, kor_tepui_cottage: 1.4, sh_assay: 1.7,
    an_tent_cottage: 1.5, dv_darbazi_cottage: 1.5, dv_supra_hall: 2.0, kl_karum_counting: 1.7, kl_suurgild_hall: 2.1,
    voth_throne_hall: 2.4, voth_judgment_hall: 2.0, voth_hammam: 1.7, voth_oubliette: 1.2, voth_crypt: 1.6, voth_kitchen: 1.5, voth_blitrit_dyeworks: 1.7,
    swa_drum_bunkhouse: 1.5, swa_cauldron_guard: 1.6, swa_torus_cottage: 1.5, swa_torus_orchard_press: 1.7, swa_torus_seed_vault: 1.5,
    et_withdrawn_cell: 1.8, et_exam_cell: 0.9, et_farside_works: 1.5,
    bp_exile_cottage: 1.5, bp_counting_court: 1.9, bp_free_press: 1.6,
    hy_yaodong_home: 1.5, hy_clan_hall: 2.0,
    yw_cyber_clinic: 1.8, yw_hub_sanctum: 2.1, yw_spoke_bunk: 1.6 };
  /* what a building of a given type is divided into, per storey (Yuni's ROOM_PROGRAM table,
     64-interiors.js): fn(level, area, shell) -> [kind, ...], the first kind holds the street door
     (ground floor) or the stair's top (upper floors). planBuilding() takes a name from here, an
     array (every storey), an array of arrays (one per storey) or a function. */
  IX.BUILDING_PROGRAMS = {
    dwelling: function (l, a) { return l ? (a >= 40 ? ['bedroom', 'bedroom', 'store'] : ['bedroom', 'store']) : (a >= 45 ? ['hall', 'kitchen', 'bedroom'] : ['hall', 'kitchen']); },
    tavern:   function (l, a) { return l ? (a >= 30 ? ['bedroom', 'bedroom'] : ['bedroom']) : ['tavern', 'kitchen', 'store']; },
    shop:     function (l) { return l ? ['bedroom', 'store'] : ['hall', 'store']; },
    workshop: function (l) { return l ? ['study', 'store'] : ['workshop', 'store']; },
    civic:    function (l) { return l ? ['study', 'library'] : ['hall', 'study']; },
    temple:   function () { return ['shrine']; },
    farm:     function () { return ['store']; },
    /* the sets' residence programmes (sets/README.md) */
    cottage:  function () { return ['cottage']; },
    house:    function (l, a) { return l ? (a >= 40 ? ['bedroom', 'bedroom', 'store'] : ['bedroom', 'store']) : (a >= 45 ? ['living', 'bedroom', 'store'] : ['living', 'bedroom']); },
    smithy:   function (l) { return l ? ['bedroom', 'store'] : ['smithy', 'store']; },
    stable:   function () { return ['stable']; }
  };

  IX.DEFAULT_PROGRAM = { require: [], optional: [{ types: ['table', 'storage', 'lamp'], max: 3 }], extra: 6 };

  IX.ROLES = {
    bed: 'back', stove: 'back', altar: 'back', shrine: 'back', counter: 'back', board: 'back',
    storage: 'wall', shelf: 'wall', rack: 'wall', stack: 'wall', loom: 'wall', workstation: 'wall', desk: 'wall',
    tool: 'wall', supply: 'wall', screen: 'wall', banner: 'wall', ladder: 'wall', vessel: 'wall', weapon: 'wall', art: 'wall',
    table: 'centre', statue: 'centre', rug: 'centre', fountain: 'centre', well: 'centre',
    lamp: 'corner', brazier: 'corner', pen: 'wall',
    seating: 'seat', bench: 'seat', chair: 'seat'
  };

  /* culture fallback chains: own culture first, then its family, then any culture (opts.fallback).
     'generic' (plain wood) and 'scrap' (post-apoc salvage) are the poor-tier sets every culture's
     poor buildings draw on (kits/catalog/krator-master-furniture-generic.js, -scrap.js), so they
     end most chains; a culture's own tiers are told apart by the wealth band (45-placer.js). */
  IX.CULTURE_FAMILY = {
    'yuni-common': ['yuni-court', 'yuni-poor', 'sahelian', 'nomad', 'order', 'generic'],
    'yuni-court': ['yuni-common', 'order', 'sahelian', 'generic'],
    'yuni-poor': ['yuni-common', 'sahelian', 'nomad', 'generic'],
    'sahelian': ['yuni-common', 'nomad', 'yuni-poor', 'generic'],
    'nomad': ['sahelian', 'eastabyss', 'yuni-common', 'yuni-poor', 'generic'],
    'order': ['yuni-court', 'yuni-common', 'generic'],
    'ancient': ['ancients-salvage', 'post-apoc'],
    'ancients-salvage': ['ancient', 'post-apoc', 'scrap'],
    'voth': ['iziz', 'generic'],
    'iziz': ['voth', 'generic'],
    'beast-rider': ['lizardmen', 'generic'],
    'generic': [],
    'scrap': ['generic'],
    'lizardmen': ['beast-rider', 'generic'],
    'eastabyss': ['nomad', 'reedlake', 'generic'],
    'xanadu': ['eastabyss', 'generic'],
    'screamer': ['scrap', 'beast-rider', 'generic'],
    'islander': ['reedlake', 'hykkousoi', 'generic'],
    'republican': ['rustic', 'post-apoc', 'generic', 'scrap'],
    'rustic': ['republican', 'painted', 'generic'],
    'painted': ['rustic', 'beast-rider', 'generic', 'scrap'],
    'timpar-kuran': ['rustic', 'painted', 'generic', 'scrap'],
    'reedlake': ['islander', 'eastabyss', 'generic'],
    'post-apoc': ['scrap', 'ancients-salvage', 'generic'],
    'hykkousoi': ['islander', 'generic'],
    'scyvoi': ['nomad', 'generic', 'scrap'],
    'talia': ['iziz', 'generic'],
    'pylon': ['iziz', 'post-apoc', 'scrap', 'generic'],
    'dasri': ['eastabyss', 'iziz', 'nomad', 'generic', 'scrap'],
    'fellgang': ['tungang', 'post-apoc', 'scrap', 'generic'],
    'jimjam': ['order', 'talia', 'iziz', 'generic', 'scrap'],
    'guari': ['talia', 'dalab', 'iziz', 'generic', 'scrap'],
    'hill-talei': [],
    'geomancer': ['yuni-court', 'yuni-common', 'sahelian', 'order', 'generic'],
    'qiblai': ['xanadu', 'order', 'eastabyss', 'generic'],
    'coyote': ['sahelian', 'nomad', 'generic', 'scrap'],
    'tabisti': ['yuni-court', 'yuni-common', 'eastabyss', 'iziz', 'generic'],
    'korona': ['beast-rider', 'islander', 'generic', 'scrap'],
    'silkhead': ['xanadu', 'qiblai', 'order', 'generic'],
    'ashnomad': ['nomad', 'zeijani', 'generic', 'scrap'],
    'dzagh-vardzi': ['rustic', 'guari', 'dalab', 'generic'],
    'kulanewa': ['republican', 'xanadu', 'iziz', 'generic'],
    'vinvolk': ['voth', 'post-apoc', 'scrap', 'generic'],
    'rinkvolk': ['post-apoc', 'rustic', 'voth', 'generic'],
    'eternian': ['generic'],
    'battered_isle': ['eternian', 'post-apoc', 'generic', 'scrap'],
    'hayrant': ['eternian', 'rustic', 'generic'],
    'yusar': ['ancient', 'ancients-salvage', 'post-apoc', 'scrap', 'generic']
  };
})(KratorInteriors);
