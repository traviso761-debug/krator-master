# kits/hullfall: Hullfall, the Station crater's scrap village (W9): the plan (2026-12-14)

Travis, 2026-12-14: "we can add a village that's built in an impact crater where a segment of the orbiting Station fell to earth;
curved hull plates form overhangs under which a thriving scrap industry village works", then "work on hullfall". The lore is
`lore/PLAN-DASRI-SPLIT.md` section 4a; the proposal doc (questions 26-31, defaults taken) is
https://claude.ai/artifact/ShsMEY349h7uXFwkhgxNSv .

## 0. As built (2026-12-14)

- **H1 the record** `src/30-hlf-record.js` (`HLFIX`, `[G data]`). The Station (torus 24 km, tube 1.4 km) and the Tooth, 600 m of
  tube: skin, 21 ring frames, six decks, the sealed compartment, 6.88 Mt. The crater on the 5.1 model (pin px 1204,901, R 900 m,
  169 m deep, the wall at about 34 degrees), its two road gaps (Saltcross, Riceford) and the crushed core under the north wall.
  16 overhangs placed round the floor's edge by a hash (one or two 30 m frame bays, 20-50 m deep, lip 6-12 m, curve 25-85 m),
  clear of the core, the roads and each other: about 22,900 m2 of shade. `audit()`: every tonne in one place (buried 56%, burned
  7%, overhangs 1.1%, cut over 290 years 3.7%, still on the floor 32%). `trade()`: about 900 t of goods a year, 388 wagon, 1,695
  camel and 904 mule loads; 2,260 t of charcoal and 181 t of Starfall's saltpeter. `village()`: 700 people, 128 households, 160
  lots, 126 of them under the plates (`fill()`: smiths at the back where the plate is highest, forges, haulers toward the lip;
  every lot clears the plate by its height and 0.6 m). `yard()`: the stacks held by their racks, the wagon by its bed.
  `tests/test-hlf.js` 18 checks with negatives.
- **H2 the pieces** `src/40-hlf-kit.js`, `src/45-hlf-pieces.js` (seeds 9651-9660): the smith family's house (two rooms, court),
  the hauler's dome in offcut plate scales (one room), the Izani buyers' house (store and counting room, the steelyard), the cutting
  forge, the cutting ground, the loading yard, the deep well, the rib gate, the sealed compartment (its hatch shut and locked), and
  the overhang: a smooth curved hull plate leaning off a breccia cliff, a street of houses and forges in its shade. kits/tin-skulls'
  toolkit (`40-ts-kit.js`: walls with door gaps, leaves, covers, plate racks) is read in place.
- **H3 the wall sheet** `src/88v-hlf-wall.js` (`hlf-wall`, seed 9661): the tightest run of three overhangs as `village()` lays
  them, with their homes.
- **H4 interiors and as built**: the three houses' rooms on kits/interiors (chain dasri, scrap, generic); `tools/asbuilt` run,
  `asbuilt/REVIEW.md`, budgets accepted (gated counts 0), ASBUILT_NIGHTLY row. The rib, the bulkhead and every plate are watched
  by core/ruins.
- **H5 the hamlet row**: `core/hamlet/ext/29v` has `dasri_scrap` (focus `salvage`, the hlf pieces pending) and W9 in
  `KHAMLET.DSV` (laid by this kit; DSV gives its census).
- **Textures**: `materials.json` (22 families: the hull on `metal.ancient.white`, the wall on `rock.megabreccia`), `tex/`.

## 1. Steps not done

- **H6 Godot** (capture pack): paused with the sim level, as the Dust-Devils' DD5 is.
- **The whole crater on the open world**: the crater carve (`core/terrain`) and the village records placed at W9's pin.
