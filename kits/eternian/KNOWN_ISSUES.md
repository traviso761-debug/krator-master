# kits/eternian: known issues

- [ ] **No culture pack in core/sockets** (`FURN_CULTURE('eternian', {pack: null})`): the State's banners (the gold
      closed-eyed face on black, green highlights) want an `eternian` pack and a closed-eyed-face symbol in
      `core/sockets/80-cultures.js` and `38-symbols.js` (the owner's sign, `patterns/eternian/sign`, is its banner cloth).
      A core change every build that takes core/sockets would rebuild for. P4's banners are the kit's own (`etBanner`, the
      owner's sign as cloth); the culture pack waits for the owner's word on that rebuild. (Confirmed 2026-11-09: P1 moved
      the pack to P4, and P4 drew the banners in the kit instead; the pack is still not in `core/sockets/80-cultures.js`.)
- [ ] **The onyx furniture is cut stone**: the ancestor niche and the visor case draw their onyx on the furniture's
      `stone` surface, which takes `f_stone`; giving them the owner's onyx wants a `FAMILY_SPLITS` row for the palette key
      `onyx` in `kits/catalog/krator-furniture-core.js` (a catalog core change every furnished build rebuilds for).
- [ ] **The relic hall's Ancient parts are drawn by the kit** (`et_relic_hall`: the turbine casing, the half-drum apse of
      white panels): PLAN.md section 6 wants a `relic` option that reads a part from the Ancient Port kit or the Ancients
      kit in place (a prow, a turbine casing, a ring segment); until then the parts are the kit's stand-ins.
- [ ] **The Clock parades once a minute on the sheet** (`91c-et-clock.js`, the record's `period`: 60 s); the page will
      tie the parade to its hour. The hands keep the sky's hour.
- [ ] **The trade buildings share one generator** (`etTrade`): a street of them reads as one family; the trades' own
      features (the kilns, vats, racks, cranes) carry the difference. A second pass per trade could vary their massing.
- [x] **In the gallery (2026-10-20)**: its own artifact, https://claude.ai/artifact/VahvUzsCKyDZjtoZBu5Txu, linked from every
      part's index; the Sanctum and the kept hosts in The Ancients and the Port (`gallery/README.md`).
- [x] **(Passes again, 2026-10-22.) The catalog's `verify.py --assert` failed on two generic fruit pieces** (`generic_fruit_bell_pod`,
      `generic_fruit_cherry`: materials missing stone, timber). Not this kit's: it fails the same without the Eternian
      file (checked 2026-10-20).
- [x] **The palace and canton staffs** were the census's one trade the kit did not carry: the Sanctum
      (`kits/ancients/targets/sanctum`) houses them. Closed 2026-11-09: the court over water (`et_heir_pavilion`,
      `et_heir_gallery`, built in P3) and the ministries (`et_ministry`) carry them, the palace itself staying the Sanctum's
      (41 of 44 carried, no gap). Tabled still: envoys and embassy staff (Farport's page, na).
- [x] **Fixed 2026-10-20 (the owner's review):** the glaze vats' and basins' water was hidden in solid stone, or z-fought
      its top (`etBasin`, hollow); the shutters z-fought the window surrounds (now 2 cm proud of them); wall heads and pier
      caps showed through the roofs (every roof is lifted over the wall's outer edge by its own slope: `etRoofLift`;
      cornices 3 cm out); the hexagonal roofs' tiles ran straight across the hexagon (`etOgee` is drawn face by face, each
      face's courses along its own eave, as `etHexHip` and `etHip` already were).
- [ ] **The cast heads (2026-12-07, `heads/HEADS.md`)**: the women are bald (MakeHuman hair is alpha cards, which a
      cast statue cannot be: sculpted hair shells are owed); at the 400 level a dark crease stays between some heads' lips
      (a fold of the decimation, not a hole); they cost the page 246 KB and the sheet about 164k triangles (494k to
      658k); the Podium still draws faceted heads (it reads `42-et-head.js` alone: add
      `42b-et-head-cast.js` to its `TARGET_READS` to give it cast heads; the Sanctum and the Forbidden City took them
      on 2026-12-08); the Godot export of the sheet was not rerun
      (its buckets take whatever the page draws).
- [ ] **The cast statues (2026-12-07, `heads/HEADS.md`, "Statues")**: they cost the page 569 KB (1296 to 1881 KB) and
      the sheet about 34k triangles; trim by packing fewer people per pose or a lower `--body` budget. Each pose but
      `stand` and `folded` is on two people only. Statues in `stone` take the kit's stone record (`stone.cut.b`), whose
      ashlar courses read as masonry on a robe: a statuary stone (`stone.alabaster` or `stone.chiselled`) would suit it.
      The Podium draws the generator's figures (it does not read `43b`; the Sanctum and the Forbidden City do, since
      2026-12-08). The Godot export was not rerun.
- [ ] **The frontier fort (`et_fort`, 2026-10-22)**: the corner towers are solid (no rooms inside the towers; a door from
      the court on each, locked, and no stair up). Its gatehouse is the city gate, so the fort carries the gate's colossi.
      The stairs pass (2026-11-03, below) gave the wall walk its two stairs and the keep a stair a storey.
- [x] **Backport Farside's works (the owner, 2026-10-26)** the next time this kit is rebuilt. Done 2026-11-09:
      `src/69-et-coast.js` (`et_kelp_kiln`, `et_lime_kiln`, `et_wrack_heap`, `et_wrack_cart`, `et_terraces`, `et_goat_fold`,
      `et_kelp_rack`), a row of the sheet, the trades in `ET_TRADES`. Farside still draws its own until its page places the
      kit's (`biomes/farside/KNOWN_ISSUES.md`); the goats are not drawn (the kit keeps no beasts). The owner's note: `biomes/farside/src/86-host-works.js`
      draws the coast's works as Eternian furniture (core/tags class `furniture`, culture `eternian`, keys `farside_<kind>`,
      tag `backport: kits/eternian`): the **kelp kiln** (a stone-lined trench, ash, a drying heap, its smoke), the **lime kiln**
      (whitewashed, a draw-arch, coral rubble), the **wrack heap**, the **wrack cart**, the **walled terraces** (dry-stone
      walls on the contour), the **goat fold** and the **drying rack** (kelp and wine weed hung as kombu and nori). Simple
      host geometry on the library's `rock.old_stone_wall`, `plaster.white_stucco_02` and `wood.weathered_brown_planks`;
      the kit's own trades (`etTrade`, the kilns and racks) should draw them properly, and Farside then places the kit's.

- [x] **The owner's buff brick (`brick.buff`, delivered 2026-10-26)** is wired (2026-11-09): `materials.json`'s `brick`
      takes it in place of the plain `brick` set the kit tinted (`tex/brick.*`, `pack.json`).
- [ ] **`card.tracery.bronze` is delivered and not wired** (the owner's nine-cell sheet: stepped, lancet and ring window heads,
      cut out). The kit draws its tracery heads as bronze bars (`etTracery`, `41-et-profile.js`), which read; a card head over
      the bars would double them. Wiring it means drawing the heads from the sheet instead (a `materials.json` family with its
      `cell`, the lancet's head an alpha card): a pass with the owner's eye on it.

## Doors, glass and the reachability audit (core/door, 2026-11-03)

The audit: every unlocked door opened, `KWALK.reach` (core/walk defaults: 0.4 m cells, a 0.45 m step, the ground walkable) flooded from each top-level building's door() records and front, bounded to its box grown 3 m; a floor counts as the building's by its walk tag. "Big" is an unreached floor of 2 m2 or more lying 1 m or more under the building's top.
- [x] Reached 215 of 998 floors before (the fixed leaf boxes stood in the doorways as blocks), 312 of 1000 after (the two declared below among them; 156 doors opened, 25 wall
      boxes cleared from doorways). The Registry's hall was still unreached: its podium and top step are 0.8 m boxes, which
      core/walk/box reads as blocks, so its door stood on nothing; their tops are declared floors now (`wkPad`), and the hall is reached.
- [ ] 688 unreached (276 big), nearly all upper storeys and roofs with no stair registered (the merchant house's three floors, the
      canal house's, the ministry's offices, the gate's and the clock's upper chambers) and the podium-borne halls whose podium
      is taller than 0.7 m (the ministry, the customs house, the ancestor gallery, the historians' house): their tops need
      `wkPad` like the Registry's, or core/walk/box a rule for a solid podium's top. The stairs are the interiors set's to plan.
- [x] **The stairs pass (2026-11-03): a stair to every storey.** Measured with `tools/walk_audit/reach_audit.py` (the audit above;
      core/walk's reach as fixed that day; the counts from `reach_dump.js --summary`, which leaves the climbs out: a stair's strip and
      landing, a ladder's rungs): 311 floors reached, 719 unreached (289 big) before; 366, 622 (256 big) after; of the unreached a
      walker could stand on (no floor within 1.2 m over them) 596 -> 497, of the big ones 217 -> 188. The stairs are
      core/engine's (`svStair`, `svStairCase`, `svWell`: open timber treads on stringers, solid stone or brick steps), every flight a
      `KWALK.strip`; no footprint grew (the ministry's steps stand 0.6 m past its declared depth, inside verify's 0.8 m). By kind,
      reached/unreached/big-standable before -> after: the merchant's house 5/12/3 -> 11/6/1 (a dog-leg a storey in the back right
      corner: the old flights climbed into the back wall), the canal house 38/50/12 -> 18/40/12 (one flight up the left wall meeting
      the back landing, the bay's upper floor carried to the room's; the counts fell with the treads, which are no floors now), the
      corner turret 2/22/11 -> 6/18/7, the canal row 1/19/2 -> 3/2/1 (its stair rose 0.5 m off the ground), the ministry 0/20/9 ->
      8/13/2 (solid podium steps, its top declared, a flank door into the hall, a dog-leg a storey), the trade buildings on `etTrade`
      (a flight a storey: rect plans up the left wall, hex plans along a face clear of furniture, the hex floors declared): the
      shophouse, printer, inn, paper mill, hex house and villa, warehouse, market hall, granary; the fort's platform, its wall walk
      (two dog-legs of solid brick out from the curtain, a landing bridging to the walk) and its keep (the fort 12/258/33 ->
      30/206/23); the ancestor gallery's keepers' door and podium steps (0/9/7 -> 2/8/6). `etWall`: a door on a plinth 0.45 to 1.2 m up gets stone
      steps; a gap with no sill given is a passage from the floor (it took a window's 0.95 m sill: the customs house's back gate).
- [ ] Left unreached after the stairs pass (256 big, 188 a walker could stand on), read with `reach_dump.js`: flat roofs behind
      parapets and the parapets' copings (the canal house, the corner turret, the shophouse, the barracks' ranges: a roof terrace
      would want its own stair or hatch), cornices under the hips, the solid bodies by design (the gate's towers, the wall towers,
      the clock's body and balcony, the withdrawal house, the kiln), the relic hall, which has no door at all (its gate is the turbine
      casing; the ancestor gallery, sealed the same way, has a keepers' door in its back wall now, with steps up its podium), the
      pier tops, and a few furniture-scale tops (the colossi's plinths, the villa's basin).
- [ ] 16 doors are locked: the facades on the pier bundles (`etWall` `o.solid`: the gate fronts, the harbour's), the ministry's and
      the faith house's civic doors on their bundles, the fort's six tower doors (solid towers). The onyx and alabaster lights stay
      stone; the mine shaft's and the reservoir mouth's dark boxes are not openings into a room and stay.

## The Order's chapterhouse at Lux (HM-16, `--chapters`, 2026-12-07)

- [ ] **The plan's "keep `et_historians_house` and give it the walled court" is drawn as core/hall's full chapter record, muted**
  (no tower, band or glyphs; Eternian stone): the house itself is not inside the court. Fitting the existing hall and its archive
  tower into the record (a reuse frame, as core/hall 20's Ancient shells) would need a frame core/hall does not have.
- [ ] **The whisper cell is the record's sealed block at the back corner**, not a cellar behind a false wall: core/hall's chapter
  has no cellar storey. The own room "the bricked cellar" is a ground-floor room of the front range.
- [ ] **The chapter is on its own page only** (`dist/eternian-chapters.html`), not on the kit's sheet or the modular page.
- [ ] **`extra/chapter/` is not in PORT.md** (`tools/audit_port.py` reads `src/` only); both files are `[draw]`.

## The towers of Fulcrum (ETTOWER, 2026-12-08)

- [ ] **A floor is one room.** A suite's floor has no walls inside it (a suite of three a floor is three beds in one hexagon), an
  office floor no ring corridor: the record's floors carry the use and the count, the drawer furnishes the hexagon. Rooms as
  `kits/interiors` items from the record are owed (`core/modhouse` `interior`), as ETMOD's houses have them.
- [ ] **No way out onto a garden crown.** The last flight ends at the top storey; the roof garden is seen from outside only.
- [ ] **The bridge is a stub.** `bridge_stub` is a railed deck shut by a bronze gate at the first setback; joining two towers
  of a comb is the city's (`settlements/fulcrum/PLAN.md` step F3), which will need the two ledges at one level.
- [ ] **The height cap is a placeholder.** `ETTOWER.CAP_H` is 62 m; the rule is a storey under the Sanctum podium's parapet,
  to be read from `kits/ancients/targets/sanctum` when Fulcrum's site is laid (step F0).
- [ ] **No level of detail.** A suite tower draws every storey's glass, floor, flight and furniture at any distance; a ward of
  towers needs `FC.LOD` lifted into `core/lod` first (ruled, step F3).
- [ ] **The record bar is solid.** The bureau's bar is a block of record store with no rooms and no way through between the
  two shafts above the ground.
- [ ] **`extra/88t` and `extra/88u` are not in PORT.md** (`tools/audit_port.py` reads `src/` only): `88t` is `[G data]`, `88u` `[draw]`.
  The same holds for the comb house: `88v` is `[G data]`, `88w` `[draw]`.

### The comb granary (`ETGRAN`, `et_mod_granary`, 2026-12-08)

- [ ] **The bins are solid as drawn.** A bin is a shut prism: the grain in it is the record's number, not a heap. The sim
  is to lay the heap (`godot/krator/CARGO.md`, the "storage" kind) and the gauge is to show its level.
- [ ] **The grain's density is a default** (`ETGRAN.GRAIN_KG_M3`, 770): `ETGRAN.holds(H, kgM3)` takes the good's own
  `kg_m3` from `CANONICAL_TRADE_GOOD_MAP`, which has no bulk grain row yet.
- [ ] **No way up.** No stair or ladder to the head house; the leg and the chutes are shapes, with no buckets or belt.
- [ ] **Seven bins only.** The plan's nineteen-bin granary (on a comb's middle nineteen lots) is not drawn.
- [ ] **The leg faces +z**, a piece's front: a city must turn the granary so the leg meets its quay. `KCITY.hex.infill`
  turns a flower by the seed, not toward the water.
- [ ] `extra/88x` is `[G data]`, `88y` `[draw]`; neither is in PORT.md (as the towers').

### The comb house (`ETCOMB`, `et_mod_comb`, 2026-12-08)

- [ ] **A household's floor is one room.** A wing's storey is a single trapezoid of about 75 m2 with a stove, two beds, a
  table and a chest; no partitions, no kitchen apart.
- [ ] **No gallery round the court** and no way onto the flat roofs: the drying racks and the roof gardens are seen, not
  reached. The flights stop at the second floor.
- [ ] **The gate hall is a plain room.** The gate's wing has a leaf on the street and an open passage to the court; no
  porter's lodge, no letter tubes on the wall beyond one rack.
- [ ] **The party wall is drawn once a line**, by the wing on its right: a cut-away of one wing shows the next wing's
  party wall as its own.
- [ ] **No level of detail**, as the towers: a dense comb of three comb houses is about 60,000 triangles and 220 pieces of
  furniture at any distance.
- [ ] **The record's people are households times five (six in the poor dress)**: planning figures until the sim's tables
  replace them (`settlements/fulcrum/PLAN.md` section 12).
