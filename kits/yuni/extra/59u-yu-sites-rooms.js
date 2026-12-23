/* ==================== kits/yuni extra 59u: the sites' buildings as rooms (YSROOMS; plain data, [G data]) ====================
   Travis, 2026-12-15: "build interiors" (for Ranger HQ and Lasso, openworld/PLAN-YUNI-SITES.md 4.1 and 4.2). Every building a
   site lives or works in is a BLOCK: rectangular CELLS on the building's own frame (x right, z forward, +z the front; metres,
   origin the footprint's centre), one room a cell, each cell its own four walls (so a wall between two rooms is two walls back
   to back), its own height and a flat mud roof. The plan is the record: the drawer (59v) draws the walls round the cells and
   cuts every door listed here; the interior (YSROOMS.interior) is one kits/interiors body a cell, as the frontier's (59f
   YFMOD.interior), so the planner draws no partition this drawer does not. No three.js, no DOM.
     YSROOMS.BLOCKS[key]     the block: {name, culture, wealth, residence, units, t, cells, doors, links}
     YSROOMS.cells(key)      the cells as {id, x0, x1, z0, z1, h, kind}
     YSROOMS.doors(key)      the street doors {id, cell, edge, x, z, w, h, n:[nx, nz]} (on the cell's outer face)
     YSROOMS.links(key)      the doorways between cells {id, a, b, x, z, w, h, n} (on the line the two walls share)
     YSROOMS.windows(key)    the windows {cell, edge, x, z, w, y0, y1, n} on the walls no other cell touches, clear of doors
     YSROOMS.interior(key)   the kits/interiors item (bodies, doors, programme), in the building's frame
     The infirmary's ward is a 'dormitory' (beds and a chest): no catalog culture this page bundles lists a piece for
     kits/interiors' 'clinic' kind, which has no alias, so a clinic would stand empty.
     YSROOMS.check(key)      [] when sound: cells inside the footprint and apart, doors on outer faces, every room reached */
(function (root) {
  'use strict';
  var T = 0.45, LINK_W = 0.9, LINK_H = 2.05;
  /* cells: [id, x0, x1, z0, z1, h (wall height), room kind]; doors: [cell, edge S|N|E|W, offset from the edge's middle, w, h];
     links: [a, b] (the doorway at the middle of the stretch they share) */
  var BLOCKS = {
    site_rangers_hall: { name: "The Rangers' hall", culture: 'yuni-common', wealth: 0.6, w: 28, d: 18, cells: [
        ['hall', -6, 6, -2.6, 6.9, 8.2, 'tavern'], ['maps', -6, 6, -8.1, -2.6, 8.2, 'war_room'],
        ['duty', -13, -6, -0.6, 6.9, 5.4, 'guard'], ['records', -13, -6, -8.1, -0.6, 5.4, 'study'],
        ['arms', 6, 13, -0.6, 6.9, 5.4, 'armoury'], ['stores', 6, 13, -8.1, -0.6, 5.4, 'store']],
      doors: [['hall', 'S', 0, 2.4, 4.2], ['duty', 'S', 0, 1.1, 2.2]],
      links: [['hall', 'maps'], ['hall', 'duty'], ['hall', 'arms'], ['duty', 'records'], ['arms', 'stores']] },
    site_barracks: { name: "Rangers' barracks", culture: 'yuni-common', wealth: 0.3, w: 30, d: 12, cells: [
        ['dorm_a', -14.5, -5, -4.5, 4.5, 4.4, 'barracks'], ['mess', -5, 2, -4.5, 4.5, 4.4, 'hall'],
        ['galley', 2, 5.6, -4.5, 4.5, 4.4, 'kitchen'], ['dorm_b', 5.6, 14.5, -4.5, 4.5, 4.4, 'barracks']],
      doors: [['dorm_a', 'S', 0, 1.1, 2.2], ['mess', 'S', 0, 1.3, 2.3], ['dorm_b', 'S', 0, 1.1, 2.2]],
      links: [['dorm_a', 'mess'], ['mess', 'galley'], ['galley', 'dorm_b']] },
    /* the watch tower's ground room (its upper mass solid, 59v): the door at the back, 2.5 m off the middle on the side that
       turns into the fort at every corner the enclosure gives (59s FACE), so it clears the wall runs */
    site_watch_tower: { name: 'Watch tower of the Rangers', culture: 'yuni-common', wealth: 0.3, w: 9, d: 9, cells: [
        ['guard', -4.3, 4.3, -4.3, 4.3, 4.2, 'guard']],
      doors: [['guard', 'N', -2.5, 1.1, 2.2]], links: [] },
    /* the gate's two piers: a guard room west of the passage, the gate wardens' armoury east, each opening off the passage on
       the fort's side of the gate leaves */
    site_fort_gate: { name: 'Fort gate with its gate guns', culture: 'yuni-common', wealth: 0.3, w: 16, d: 10, cells: [
        ['west', -7.9, -2.9, -4.7, 4.7, 4.2, 'guard'], ['east', 2.9, 7.9, -4.7, 4.7, 4.2, 'armoury']],
      doors: [['west', 'E', -1.8, 1.0, 2.1], ['east', 'W', -1.8, 1.0, 2.1]], links: [] },
    /* Lasso's hired hands (Free Dasri drovers): a one-room mud home and its store, a brush ramada in front; in the Dasri manner,
       drawn on this engine (kits/dasri is on another) */
    site_hands_hut: { name: "A hired hand's hut", culture: 'dasri', wealth: 0.15, residence: true, w: 8, d: 9, cells: [
        ['home', -3.9, 0.6, -4.5, 1.5, 3.2, 'cottage'], ['store', 0.6, 3.9, -4.5, 1.5, 2.9, 'store']],
      doors: [['home', 'S', 0, 1.0, 2.0]], links: [['home', 'store']] },
    site_storehouse: { name: "The quartermaster's store", culture: 'yuni-common', wealth: 0.3, w: 22, d: 10, cells: [
        ['bay_a', -10.5, -3.5, -4.6, 4.6, 5.0, 'store'], ['bay_b', -3.5, 3.5, -4.6, 4.6, 5.0, 'armoury'], ['bay_c', 3.5, 10.5, -4.6, 4.6, 5.0, 'store']],
      doors: [['bay_a', 'S', 0, 1.8, 2.6], ['bay_b', 'S', 0, 1.8, 2.6], ['bay_c', 'S', 0, 1.8, 2.6]],
      links: [['bay_a', 'bay_b'], ['bay_b', 'bay_c']] },
    site_smithy: { name: "The fort's smithy", culture: 'yuni-common', wealth: 0.3, w: 12, d: 12, cells: [
        ['forge', -6, 1.5, -4.5, 4.5, 4.6, 'smithy'], ['coal', 1.5, 6, -4.5, 4.5, 4.0, 'store']],
      doors: [['forge', 'S', 0, 2.2, 2.6]], links: [['forge', 'coal']] },
    site_infirmary: { name: "The surgeon's infirmary", culture: 'yuni-common', wealth: 0.4, w: 12, d: 12, cells: [
        ['ward', -6, 1, -5, 5, 4.2, 'dormitory'], ['surgery', 1, 6, -5, 0, 4.2, 'study'], ['kitchen', 1, 6, 0, 5, 4.2, 'kitchen']],
      doors: [['ward', 'S', 0, 1.3, 2.3], ['kitchen', 'S', 0, 1.0, 2.1]], links: [['ward', 'surgery'], ['ward', 'kitchen']] },
    site_commander_house: { name: "The commander's house", culture: 'yuni-common', wealth: 0.65, residence: true, w: 14, d: 14, cells: [
        ['hall', -6, 3, 0, 7, 4.6, 'hall'], ['office', 3, 7, 0, 7, 4.6, 'study'], ['bed', -6, 0, -7, 0, 4.6, 'bedroom'], ['kitchen', 0, 7, -7, 0, 4.6, 'kitchen']],
      doors: [['hall', 'S', -1.5, 1.3, 2.4]], links: [['hall', 'office'], ['hall', 'bed'], ['hall', 'kitchen']] },
    site_officers_house: { name: "An officer's house", culture: 'yuni-common', wealth: 0.45, residence: true, w: 12, d: 12, cells: [
        ['living', -5.5, 1.5, -1, 5.5, 4.2, 'living'], ['bed', 1.5, 5.5, -1, 5.5, 4.2, 'bedroom'],
        ['kitchen', -5.5, 1, -5.5, -1, 4.2, 'kitchen'], ['store', 1, 5.5, -5.5, -1, 4.2, 'store']],
      doors: [['living', 'S', -2, 1.1, 2.2]], links: [['living', 'bed'], ['living', 'kitchen'], ['kitchen', 'store']] },
    site_family_row: { name: 'Two rangers\' family homes', culture: 'yuni-poor', wealth: 0.2, residence: true, units: 2, w: 11, d: 11, cells: [
        ['home_a', -5.5, 0, -2.2, 5.5, 3.6, 'cottage'], ['home_b', 0, 5.5, -2.2, 5.5, 3.6, 'cottage'],
        ['store_a', -5.5, 0, -5.5, -2.2, 3.2, 'store'], ['store_b', 0, 5.5, -5.5, -2.2, 3.2, 'store']],
      doors: [['home_a', 'S', 0, 1.0, 2.1], ['home_b', 'S', 0, 1.0, 2.1]], links: [['home_a', 'store_a'], ['home_b', 'store_b']] },
    site_caravanserai: { name: "The Guild's caravanserai", culture: 'yuni-common', wealth: 0.4, w: 14, d: 12, cells: [
        ['taproom', -7, 2, -1, 6, 4.4, 'tavern'], ['kitchen', -7, -2, -6, -1, 4.0, 'kitchen'], ['store', -2, 2, -6, -1, 4.0, 'store'],
        ['dorm', 2, 7, -6, 6, 4.4, 'dormitory']],
      doors: [['taproom', 'S', -2.5, 1.4, 2.4], ['dorm', 'S', 0, 1.1, 2.2]],
      links: [['taproom', 'kitchen'], ['kitchen', 'store'], ['taproom', 'dorm']] },
    site_counting_house: { name: "The Guild's counting house", culture: 'yuni-common', wealth: 0.55, residence: true, w: 11, d: 9, cells: [
        ['counting', -5.5, 1, -4.5, 4.5, 4.4, 'counting_house'], ['factor', 1, 5.5, -4.5, 0, 4.0, 'cottage'], ['strong', 1, 5.5, 0, 4.5, 4.0, 'store']],
      doors: [['counting', 'S', -1.5, 1.2, 2.3]], links: [['counting', 'factor'], ['counting', 'strong']] },
    site_survey_house: { name: "The Geomancers' survey house", culture: 'geomancer', wealth: 0.5, w: 13, d: 10, cells: [
        ['chapter', -6.5, 0, -5, 5, 4.4, 'geo_chapter'], ['assay', 0, 6.5, -5, 0, 4.0, 'geo_assay'], ['bunks', 0, 6.5, 0, 5, 4.0, 'dormitory']],
      doors: [['chapter', 'S', -1, 1.2, 2.3], ['bunks', 'S', 0, 1.0, 2.1]], links: [['chapter', 'assay'], ['chapter', 'bunks']] },
    site_geo_workshop: { name: "The Geomancers' workshop", culture: 'geomancer', wealth: 0.4, w: 13, d: 11, cells: [
        ['shop', -6.5, 0, -5.5, 5.5, 4.6, 'workshop'], ['store', 0, 6.5, -5.5, 5.5, 4.0, 'store']],
      doors: [['shop', 'S', 0, 2.2, 2.6]], links: [['shop', 'store']] },

    /* ---- S2 and S3 (Travis, 2026-12-21: "do s2 and s3"; openworld/PLAN-YUNI-SITES.md 3.2, 3.3 and 5.1) ---- */
    /* Upsprings: the Order's well-house over the spring's outflow (the one Gaudi piece): the water hall where the warden keeps
       the ledger of who draws, the keeper's room, the tank room behind and a store */
    site_well_house: { name: "The Order's well-house", culture: 'yuni-common', wealth: 0.55, w: 16, d: 12, cells: [
        ['hall', -4.5, 4.5, -1.5, 5.5, 6.4, 'study'], ['keeper', -7.8, -4.5, -5.5, 5.5, 4.6, 'bedroom'],
        ['tank', -4.5, 4.5, -5.5, -1.5, 4.6, 'kitchen'], ['store', 4.5, 7.8, -5.5, 5.5, 4.6, 'store']],
      doors: [['hall', 'S', 0, 2.0, 3.2]], links: [['hall', 'keeper'], ['hall', 'tank'], ['hall', 'store']] },
    /* a muster serai's range (Upsprings' yard, Downback's relay): the drovers' taproom, its kitchen and store, the dormitory */
    site_serai_range: { name: "A muster serai's range", culture: 'yuni-common', wealth: 0.4, w: 14, d: 12, cells: [
        ['taproom', -7, 2, -1, 6, 4.4, 'tavern'], ['kitchen', -7, -2, -6, -1, 4.0, 'kitchen'], ['store', -2, 2, -6, -1, 4.0, 'store'],
        ['dorm', 2, 7, -6, 6, 4.4, 'dormitory']],
      doors: [['taproom', 'S', -2.5, 1.4, 2.4], ['dorm', 'S', 0, 1.1, 2.2]],
      links: [['taproom', 'kitchen'], ['kitchen', 'store'], ['taproom', 'dorm']] },
    /* a trade's shop house on the road: the shop at the front, the family's room beside it, the kitchen and store behind */
    site_shop_house: { name: 'A shop house on the road', culture: 'yuni-common', wealth: 0.35, residence: true, w: 12, d: 10, cells: [
        ['shop', -6, 1, -0.5, 5, 4.2, 'workshop'], ['home', 1, 6, -0.5, 5, 4.2, 'cottage'],
        ['kitchen', -6, 0, -5, -0.5, 3.8, 'kitchen'], ['store', 0, 6, -5, -0.5, 3.8, 'store']],
      doors: [['shop', 'S', 0, 2.0, 2.5], ['home', 'S', 0, 1.0, 2.1]], links: [['shop', 'kitchen'], ['home', 'store'], ['shop', 'home']] },
    /* a middling Yuni house near the spring (or on Downback's upper bench) */
    site_village_house: { name: 'A Yuni house (middling)', culture: 'yuni-common', wealth: 0.45, residence: true, w: 12, d: 12, cells: [
        ['living', -5.5, 1.5, -1, 5.5, 4.2, 'living'], ['bed', 1.5, 5.5, -1, 5.5, 4.2, 'bedroom'],
        ['kitchen', -5.5, 1, -5.5, -1, 4.2, 'kitchen'], ['store', 1, 5.5, -5.5, -1, 4.2, 'store']],
      doors: [['living', 'S', -2, 1.1, 2.2]], links: [['living', 'bed'], ['living', 'kitchen'], ['kitchen', 'store']] },
    /* a poor house down the fan: one room and its store */
    site_village_hut: { name: 'A Yuni house (poor)', culture: 'yuni-poor', wealth: 0.15, residence: true, w: 9, d: 9, cells: [
        ['home', -4.5, 1, -4.5, 4.5, 3.4, 'cottage'], ['store', 1, 4.5, -4.5, 4.5, 3.0, 'store']],
      doors: [['home', 'S', 0, 1.0, 2.0]], links: [['home', 'store']] },
    /* Downback's lower bench: a Tabisti house (kits/eastern-abyssal is on Locus's frame, not this engine: drawn in the Tabisti
       manner here, as Lasso's Dasri huts are): the living room and the sleeping room, the store behind, a lattice porch */
    site_tabisti_house: { name: 'A Tabisti house (the lower bench)', culture: 'tabisti', wealth: 0.3, residence: true, w: 11, d: 10, cells: [
        ['living', -5.5, 1, -1, 5, 3.8, 'living'], ['bed', 1, 5.5, -1, 5, 3.8, 'bedroom'], ['store', -5.5, 5.5, -5, -1, 3.4, 'kitchen']],
      doors: [['living', 'S', -1.5, 1.1, 2.2]], links: [['living', 'bed'], ['living', 'store']] },
    /* a toll gate on Downback's highway: the toll-keeper's room and the gate store either side of the passage, each door off it */
    site_toll_gate: { name: 'Toll gate on the scarp highway', culture: 'yuni-common', wealth: 0.3, w: 12, d: 5, cells: [
        ['toll', -6, -2.5, -2.5, 2.5, 3.8, 'guard'], ['store', 2.5, 6, -2.5, 2.5, 3.8, 'store']],
      doors: [['toll', 'E', 0, 1.0, 2.1], ['store', 'W', 0, 1.0, 2.1]], links: [] },
    /* Spindle Fan: the frontier waystation, the expedition base (civic, so its Gaudi work): the common room, the map room where
       the Loom's crews are planned, the bunks, the kitchen and the stores */
    site_waystation: { name: 'The frontier waystation', culture: 'yuni-common', wealth: 0.5, w: 24, d: 16, cells: [
        ['common', -6, 6, -2, 7, 6.8, 'tavern'], ['maps', -6, 6, -7, -2, 6.8, 'war_room'], ['bunks', -11.5, -6, -7, 7, 4.6, 'dormitory'],
        ['stores', 6, 11.5, -7, 0, 4.6, 'store'], ['kitchen', 6, 11.5, 0, 7, 4.6, 'kitchen']],
      doors: [['common', 'S', 0, 2.4, 3.6], ['bunks', 'S', 0, 1.1, 2.2]],
      links: [['common', 'maps'], ['common', 'bunks'], ['common', 'kitchen'], ['kitchen', 'stores']] },
    /* the rope store for the Loom's cable crews: the rope walk, the hemp store and the coil store */
    site_rope_store: { name: "The cable crews' rope store", culture: 'yuni-common', wealth: 0.3, w: 20, d: 9, cells: [
        ['walk', -9.5, -2.5, -4, 4, 4.4, 'workshop'], ['hemp', -2.5, 4, -4, 4, 4.4, 'store'], ['coils', 4, 9.5, -4, 4, 4.4, 'store']],
      doors: [['walk', 'S', 0, 2.2, 2.6]], links: [['walk', 'hemp'], ['hemp', 'coils']] },
    site_salt_shed: { name: 'Salt shed', culture: 'yuni-common', wealth: 0.2, w: 10, d: 8, cells: [
        ['salt', -4.8, 4.8, -3.8, 3.8, 4.0, 'store']],
      doors: [['salt', 'S', 0, 2.0, 2.5]], links: [] },
    /* the granary (civic): two bays under the Sahel cones */
    site_granary: { name: 'The granary', culture: 'yuni-common', wealth: 0.3, w: 14, d: 10, cells: [
        ['bay_a', -6.8, 0, -4.6, 4.6, 5.4, 'store'], ['bay_b', 0, 6.8, -4.6, 4.6, 5.4, 'store']],
      doors: [['bay_a', 'S', 0, 1.6, 2.5], ['bay_b', 'S', 0, 1.6, 2.5]], links: [['bay_a', 'bay_b']] },
    /* a frontier homestead along the leat: the longhouse at the back of its walled yard (living room, bedroom, kitchen) and a
       store in the yard's corner */
    site_homestead: { name: 'A frontier homestead', culture: 'yuni-poor', wealth: 0.3, residence: true, w: 16, d: 14, cells: [
        ['living', -7.5, -1, -6.5, 0.5, 3.8, 'living'], ['bed', -1, 3.5, -6.5, 0.5, 3.8, 'bedroom'], ['kitchen', 3.5, 7.5, -6.5, 0.5, 3.8, 'kitchen'],
        ['store', 4, 7.5, 0.5, 4, 3.0, 'store']],
      doors: [['living', 'S', 0, 1.1, 2.2]], links: [['living', 'bed'], ['bed', 'kitchen'], ['kitchen', 'store']] },
    /* a claim's dugout: one room cut into the loess, bermed to its roof on three sides (no windows there), the door in the cut */
    site_dugout: { name: "A claim's dugout", culture: 'yuni-poor', wealth: 0.1, residence: true, w: 9, d: 8, blind: ['N', 'E', 'W'], cells: [
        ['home', -3.6, 3.6, -2.8, 2.2, 2.8, 'cottage']],
      doors: [['home', 'S', 0, 1.0, 2.0]], links: [] },

    /* ---- S4 to S6 (Travis, 2026-12-21: "do s4-6"; openworld/PLAN-YUNI-SITES.md 3.4, 3.5, 5.2, 5.3, 5.4) ---- */
    /* Darling and Ostrukh: the factor's (or the agronomist's) big house: hall and office at the front, two bedrooms and the
       kitchen behind */
    site_factor_house: { name: "The factor's big house", culture: 'yuni-common', wealth: 0.7, residence: true, w: 16, d: 14, cells: [
        ['hall', -7.5, 1, -0.5, 6.5, 4.6, 'living'], ['office', 1, 7.5, -0.5, 6.5, 4.6, 'study'],
        ['bed', -7.5, -2, -6.5, -0.5, 4.2, 'bedroom'], ['bed2', -2, 2.5, -6.5, -0.5, 4.2, 'bedroom'], ['kitchen', 2.5, 7.5, -6.5, -0.5, 4.2, 'kitchen']],
      doors: [['hall', 'S', -1.5, 1.3, 2.4]], links: [['hall', 'office'], ['hall', 'bed'], ['hall', 'bed2'], ['office', 'kitchen']] },
    /* Darling's two gates in its basalt wall: the gate guard's room and the gate store either side of the passage */
    site_basalt_gate: { name: "Darling's gate (dry-stone basalt)", culture: 'yuni-common', wealth: 0.3, w: 14, d: 6, cells: [
        ['guard', -7, -2.5, -3, 3, 4.0, 'guard'], ['store', 2.5, 7, -3, 3, 4.0, 'store']],
      doors: [['guard', 'E', 0, 1.0, 2.1], ['store', 'W', 0, 1.0, 2.1]], links: [] },
    /* Darling's frontier hall on the square (civic): the meeting hall, the records, the kitchen behind, the stores */
    site_frontier_hall: { name: "Darling's frontier hall", culture: 'yuni-common', wealth: 0.5, w: 20, d: 14, cells: [
        ['hall', -6, 6, -3, 7, 6.4, 'tavern'], ['records', -10, -6, -7, 7, 4.6, 'study'], ['stores', 6, 10, -7, 7, 4.6, 'store'],
        ['kitchen', -6, 6, -7, -3, 4.6, 'kitchen']],
      doors: [['hall', 'S', 0, 2.4, 3.6]], links: [['hall', 'records'], ['hall', 'stores'], ['hall', 'kitchen']] },
    /* Ostrukh's ghaunt-ox byres: the byre and the herder's room */
    site_byre: { name: 'Ghaunt-ox byre', culture: 'yuni-poor', wealth: 0.2, residence: true, w: 18, d: 10, cells: [
        ['byre', -9, 3, -5, 5, 4.4, 'store'], ['herder', 3, 9, -5, 5, 3.8, 'cottage']],
      doors: [['byre', 'S', 0, 2.6, 2.8], ['herder', 'S', 0, 1.0, 2.1]], links: [['byre', 'herder']] },
    /* Ostrukh's priory of the Order (HM-07; its full plan is the chapters page's, kits/yuni --chapters): the chapter room, the
       refectory, the dorter, the kitchen and the store, on the top terrace */
    site_priory: { name: "The Order's priory at Ostrukh", culture: 'yuni-common', wealth: 0.6, w: 22, d: 16, cells: [
        ['chapter', -5, 1, -1, 7, 6.6, 'study'], ['vestry', 1, 5, -1, 7, 4.8, 'store'], ['refectory', -11, -5, -1, 7, 4.8, 'tavern'],
        ['dorter', -11, 0, -7, -1, 4.8, 'dormitory'], ['kitchen', 0, 5, -7, -1, 4.8, 'kitchen'], ['store', 5, 11, -7, 7, 4.8, 'store']],
      doors: [['chapter', 'S', 0, 2.2, 3.4], ['refectory', 'S', 0, 1.1, 2.2]],
      links: [['chapter', 'refectory'], ['chapter', 'dorter'], ['chapter', 'vestry'], ['vestry', 'kitchen'], ['vestry', 'store']] },
    /* Sista Riba: a landholder's courtyard house: three ranges round a court open to the road behind its wall and gate */
    site_courtyard_house: { name: "A landholder's courtyard house", culture: 'yuni-common', wealth: 0.5, residence: true, w: 16, d: 16, cells: [
        ['living', -8, -3.5, -2, 8, 4.2, 'living'], ['bed', -8, -3.5, -8, -2, 4.2, 'bedroom'], ['kitchen', -3.5, 3.5, -8, -2, 4.2, 'kitchen'],
        ['store', 3.5, 8, -8, -2, 4.0, 'store'], ['bed2', 3.5, 8, -2, 8, 4.2, 'bedroom']],
      doors: [['living', 'E', 0, 1.1, 2.2], ['kitchen', 'S', 0, 1.1, 2.2], ['bed2', 'W', 0, 1.0, 2.1]],
      links: [['living', 'bed'], ['kitchen', 'store'], ['bed2', 'store']] },
    /* Sista Riba's mill on its leat: the mill room, the miller's room and the flour store */
    site_mill: { name: 'The mill on the leat', culture: 'yuni-common', wealth: 0.35, residence: true, w: 14, d: 10, cells: [
        ['mill', -7, -1, -5, 5, 5.4, 'workshop'], ['miller', -1, 7, -5, 1, 4.2, 'cottage'], ['store', -1, 7, 1, 5, 4.2, 'store']],
      doors: [['mill', 'S', 0, 2.2, 2.6], ['store', 'S', 0, 1.0, 2.1]], links: [['mill', 'miller'], ['mill', 'store'], ['miller', 'store']] },
    /* Sista Riba's small chapter house of the Order (civic): the chapter room, the keeper's room, the kitchen */
    site_chapter_house: { name: "The Order's chapter house (small)", culture: 'yuni-common', wealth: 0.5, w: 14, d: 10, cells: [
        ['chapter', -7, 2, 0, 5, 6.0, 'study'], ['library', -7, 2, -5, 0, 4.4, 'store'], ['keeper', 2, 7, -5, 0, 4.4, 'bedroom'], ['kitchen', 2, 7, 0, 5, 4.4, 'kitchen']],
      doors: [['chapter', 'S', 0, 1.8, 3.2]], links: [['chapter', 'library'], ['library', 'keeper'], ['chapter', 'kitchen']] },
    /* Bissa: the Geomancers' still on the bank (its column outside), the office and the store */
    site_still: { name: "The Geomancers' still", culture: 'geomancer', wealth: 0.4, w: 16, d: 10, cells: [
        ['still', -8, -1, -5, 5, 6.0, 'workshop'], ['office', -1, 8, -5, 0, 4.2, 'study'], ['store', -1, 8, 0, 5, 4.2, 'store']],
      doors: [['still', 'S', 0, 2.4, 2.8], ['store', 'S', 0, 1.0, 2.1]], links: [['still', 'office'], ['still', 'store']] },
    /* Bissa's workers' lines: four one-room homes under one roof, a door each on the street */
    site_workers_line: { name: "Workers' line (four homes)", culture: 'yuni-poor', wealth: 0.15, residence: true, units: 4, w: 24, d: 8, cells: [
        ['h1', -12, -6, -4, 4, 3.6, 'cottage'], ['h2', -6, 0, -4, 4, 3.6, 'cottage'], ['h3', 0, 6, -4, 4, 3.6, 'cottage'], ['h4', 6, 12, -4, 4, 3.6, 'cottage']],
      doors: [['h1', 'S', 0, 1.0, 2.1], ['h2', 'S', 0, 1.0, 2.1], ['h3', 'S', 0, 1.0, 2.1], ['h4', 'S', 0, 1.0, 2.1]], links: [] },
    /* Pit-Head 04: a Roper's felt claim (one room, felt over a frame), the ingot store bounded by its racks and the tally room,
       the fodder and food store; on the rim the windlass houses and the bothy */
    site_felt_claim: { name: "A Roper's felt claim", culture: 'nomad', wealth: 0.1, residence: true, w: 7, d: 7, cells: [
        ['home', -3.3, 3.3, -3.3, 3.3, 2.8, 'cottage']],
      doors: [['home', 'S', 0, 1.0, 1.9]], links: [] },
    site_ingot_store: { name: 'The wax-ingot store (its racks)', culture: 'yuni-common', wealth: 0.3, w: 12, d: 8, cells: [
        ['racks', -6, 1, -4, 4, 4.4, 'store'], ['tally', 1, 6, -4, 4, 4.0, 'study']],
      doors: [['racks', 'S', 0, 1.8, 2.5]], links: [['racks', 'tally']] },
    site_fodder_store: { name: 'Fodder and food store', culture: 'yuni-common', wealth: 0.2, w: 14, d: 8, cells: [
        ['fodder', -7, 0, -4, 4, 4.6, 'store'], ['food', 0, 7, -4, 4, 4.2, 'kitchen']],
      doors: [['fodder', 'S', 0, 2.2, 2.6], ['food', 'S', 0, 1.0, 2.1]], links: [['fodder', 'food']] },
    site_windlass_house: { name: 'Windlass house (the Arete Way rim)', culture: 'yuni-common', wealth: 0.2, w: 12, d: 10, cells: [
        ['drum', -6, 1, 0, 5, 5.6, 'workshop'], ['rope', -6, 1, -5, 0, 4.2, 'store'], ['crew', 1, 6, -5, 5, 4.2, 'barracks']],
      doors: [['drum', 'S', 0, 2.4, 2.8]], links: [['drum', 'crew'], ['drum', 'rope']] },
    site_bothy: { name: 'The rim bothy', culture: 'yuni-poor', wealth: 0.15, residence: true, w: 9, d: 8, cells: [
        ['bothy', -4.5, 0.8, -4, 4, 3.4, 'cottage'], ['store', 0.8, 4.5, -4, 4, 3.2, 'store']],
      doors: [['bothy', 'S', 0, 1.0, 2.0]], links: [['bothy', 'store']] }
  };
  /* Darling's homesteads are the frontier homestead's plan in dry-stone basalt under sod (the drawer's look differs) */
  BLOCKS.site_stone_homestead = Object.assign({}, BLOCKS.site_homestead, { name: 'A basalt homestead (sod roof)' });
  var KINDS = ['audience', 'hall', 'war_room', 'guard', 'study', 'armoury', 'store', 'barracks', 'kitchen', 'smithy', 'clinic', 'bedroom', 'living',
    'cottage', 'tavern', 'dormitory', 'counting_house', 'geo_chapter', 'geo_assay', 'workshop'];
  var N = { S: [0, 1], N: [0, -1], E: [1, 0], W: [-1, 0] };
  function r3(v) { return Math.round(v * 1000) / 1000; }
  function B(key) { var b = BLOCKS[key]; if (!b) throw new Error('YSROOMS: no block ' + key); return b; }
  function cells(key) { return B(key).cells.map(function (c) { return { id: c[0], x0: c[1], x1: c[2], z0: c[3], z1: c[4], h: c[5], kind: c[6] }; }); }
  function byId(key) { var o = {}; cells(key).forEach(function (c) { o[c.id] = c; }); return o; }
  function edgeOf(c, e) {   /* the edge's line and its span: {fixed axis value, along lo..hi, along axis} */
    if (e === 'S') return { x: null, z: c.z1, lo: c.x0, hi: c.x1 }; if (e === 'N') return { x: null, z: c.z0, lo: c.x0, hi: c.x1 };
    if (e === 'E') return { x: c.x1, z: null, lo: c.z0, hi: c.z1 }; return { x: c.x0, z: null, lo: c.z0, hi: c.z1 };
  }
  function doors(key) { var C = byId(key);
    return B(key).doors.map(function (d, i) { var c = C[d[0]], E = edgeOf(c, d[1]), m = (E.lo + E.hi) / 2 + d[2];
      return { id: 'door.' + d[0] + '.' + i, cell: d[0], edge: d[1], x: r3(E.x == null ? m : E.x), z: r3(E.z == null ? m : E.z), w: d[3], h: d[4], n: N[d[1]] }; });
  }
  /* the stretch two cells share: the edge of a facing b, and its overlap */
  function shared(a, b) {
    var e = null, x = null, z = null, lo, hi;
    if (Math.abs(a.x1 - b.x0) < 1e-6) { e = 'E'; x = a.x1; lo = Math.max(a.z0, b.z0); hi = Math.min(a.z1, b.z1); }
    else if (Math.abs(b.x1 - a.x0) < 1e-6) { e = 'W'; x = a.x0; lo = Math.max(a.z0, b.z0); hi = Math.min(a.z1, b.z1); }
    else if (Math.abs(a.z1 - b.z0) < 1e-6) { e = 'S'; z = a.z1; lo = Math.max(a.x0, b.x0); hi = Math.min(a.x1, b.x1); }
    else if (Math.abs(b.z1 - a.z0) < 1e-6) { e = 'N'; z = a.z0; lo = Math.max(a.x0, b.x0); hi = Math.min(a.x1, b.x1); }
    if (!e || hi - lo <= 0) return null;
    return { ea: e, eb: { E: 'W', W: 'E', S: 'N', N: 'S' }[e], x: x, z: z, lo: lo, hi: hi };
  }
  function links(key) { var C = byId(key);
    return B(key).links.map(function (l) { var a = C[l[0]], b = C[l[1]], s = a && b ? shared(a, b) : null;
      if (!s) return { id: 'link.' + l[0] + '.' + l[1], a: l[0], b: l[1], bad: 'no shared wall' };
      var m = r3((s.lo + s.hi) / 2);
      return { id: 'link.' + l[0] + '.' + l[1], a: l[0], b: l[1], ea: s.ea, eb: s.eb, x: s.x == null ? m : r3(s.x), z: s.z == null ? m : r3(s.z),
        w: LINK_W, h: LINK_H, n: N[s.ea], span: r3(s.hi - s.lo) }; });
  }
  /* windows on each edge stretch no other cell touches: one every ~3.6 m, 0.8 x 1.0, sill 1.2, 1.1 m clear of a door */
  function windows(key) { var C = cells(key), D = doors(key), out = [];
    var blind = B(key).blind || [];   /* edges bermed or built against: no windows there */
    C.forEach(function (c) { ['S', 'N', 'E', 'W'].forEach(function (e) {
      if (blind.indexOf(e) >= 0) return;
      var E = edgeOf(c, e), free = [[E.lo, E.hi]];
      C.forEach(function (o) { if (o === c) return; var s = shared(c, o); if (!s || s.ea !== e) return;
        free = free.reduce(function (acc, f) { if (s.hi <= f[0] || s.lo >= f[1]) acc.push(f); else { if (s.lo > f[0]) acc.push([f[0], s.lo]); if (s.hi < f[1]) acc.push([s.hi, f[1]]); } return acc; }, []); });
      free.forEach(function (f) { var L = f[1] - f[0] - 2 * T, n = Math.floor(L / 3.6); if (n < 1) return;
        for (var i = 0; i < n; i++) { var u = f[0] + T + L * (i + 0.5) / n;
          var near = D.some(function (d) { return d.cell === c.id && d.edge === e && Math.abs((E.x == null ? d.x : d.z) - u) < d.w / 2 + 1.1; });
          if (near) continue;
          out.push({ cell: c.id, edge: e, x: r3(E.x == null ? u : E.x), z: r3(E.z == null ? u : E.z), w: 0.8, y0: 1.2, y1: Math.min(2.2, c.h - 0.9), n: N[e] }); } }); }); });
    return out;
  }
  /* the kits/interiors item: one body a cell (its outer face the poly, walls inset), the street doors and the doorways */
  function interior(key) { var b = B(key), C = cells(key), D = doors(key), L = links(key).filter(function (l) { return !l.bad; });
    var bodies = C.map(function (c) {
      var dd = D.filter(function (d) { return d.cell === c.id; }).map(function (d) { return { at: [d.x, d.z], w: Math.min(1.2, d.w) }; })
        .concat(L.filter(function (l) { return l.a === c.id || l.b === c.id; }).map(function (l) { return { at: [l.x, l.z], w: l.w, link: l.id }; }));
      return { id: c.id, poly: [[c.x0, c.z0], [c.x1, c.z0], [c.x1, c.z1], [c.x0, c.z1]], y: 0, levels: [{ h: r3(c.h - 0.3) }], wall: T, slab: 0.25,
        roof: 'flat', inset: true, doors: dd, program: [[c.kind]] }; });
    return { key: 'ys_' + key, set: 'yuni-sites', name: b.name, culture: b.culture, wealth: b.wealth,
      types: b.residence ? ['single-family dwelling'] : ['civic'], lot: [b.w, b.d], bodies: bodies, rooms: [], units: b.units || 1,
      residence: !!b.residence, links: L, note: 'made from record (YSROOMS.interior): ' + C.length + ' cells' };
  }
  function check(key) { var b = B(key), C = cells(key), bad = [];
    C.forEach(function (c) {
      if (c.x0 < -b.w / 2 - 1e-6 || c.x1 > b.w / 2 + 1e-6 || c.z0 < -b.d / 2 - 1e-6 || c.z1 > b.d / 2 + 1e-6) bad.push(key + '.' + c.id + ': outside the footprint');
      if (c.x1 - c.x0 - 2 * T < 2.2 || c.z1 - c.z0 - 2 * T < 2.2) bad.push(key + '.' + c.id + ': narrower than 2.2 m inside');
      if (KINDS.indexOf(c.kind) < 0) bad.push(key + '.' + c.id + ': unknown room kind ' + c.kind); });
    for (var i = 0; i < C.length; i++) for (var j = i + 1; j < C.length; j++) { var a = C[i], q = C[j];
      if (a.x0 < q.x1 - 1e-6 && q.x0 < a.x1 - 1e-6 && a.z0 < q.z1 - 1e-6 && q.z0 < a.z1 - 1e-6) bad.push(key + ': cells ' + a.id + ' and ' + q.id + ' overlap'); }
    doors(key).forEach(function (d) {   /* a street door on a stretch no other cell covers */
      C.forEach(function (o) { if (o.id === d.cell) return; var s = shared(byId(key)[d.cell], o);
        if (s && s.ea === d.edge && (d.edge === 'S' || d.edge === 'N' ? d.x : d.z) > s.lo - d.w / 2 && (d.edge === 'S' || d.edge === 'N' ? d.x : d.z) < s.hi + d.w / 2) bad.push(key + ': ' + d.id + ' opens into ' + o.id); });
      var E = edgeOf(byId(key)[d.cell], d.edge), u = d.edge === 'S' || d.edge === 'N' ? d.x : d.z;
      if (u - d.w / 2 < E.lo + T || u + d.w / 2 > E.hi - T) bad.push(key + ': ' + d.id + ' runs into a corner'); });
    links(key).forEach(function (l) { if (l.bad) bad.push(key + ': ' + l.id + ' ' + l.bad); else if (l.span < l.w + 2 * T + 0.4) bad.push(key + ': ' + l.id + ' too short a shared wall'); });
    /* every room reached from a street door through the doorways */
    var seen = {}, q = doors(key).map(function (d) { return d.cell; }), L = links(key);
    while (q.length) { var id = q.shift(); if (seen[id]) continue; seen[id] = 1;
      L.forEach(function (l) { if (l.a === id && !seen[l.b]) q.push(l.b); if (l.b === id && !seen[l.a]) q.push(l.a); }); }
    C.forEach(function (c) { if (!seen[c.id]) bad.push(key + '.' + c.id + ': not reached from the street'); });
    if (b.residence) { var ks = C.map(function (c) { return c.kind; });
      var beds = ks.filter(function (k) { return k === 'cottage' || k === 'bedroom'; }).length, food = ks.some(function (k) { return k === 'cottage' || k === 'kitchen'; });
      if (beds < (b.units || 1) || !food) bad.push(key + ': a residence without a bed for each unit and a kitchen or hearth room'); }
    return bad;
  }
  var API = { T: T, BLOCKS: BLOCKS, KINDS: KINDS, cells: cells, doors: doors, links: links, windows: windows, interior: interior, check: check,
    keys: function () { return Object.keys(BLOCKS); } };
  root.YSROOMS = API;
  if (typeof module !== 'undefined' && module.exports) module.exports = API;
})(typeof globalThis !== 'undefined' ? globalThis : this);
