# Xanadu, Oidong and the High Rift: known issues

- [ ] **Route A is 244 km at the plan's pixels, not ~82 km.** The Twins plan's itinerary (`biomes/twins/PLAN.md` 3.1) gives
      A1 938,1496 > 978,1468 (98 km at 2 km a pixel; the plan says ~40 km) and its sprints 9 km each (the plan: 3-4 km). The tubes
      are laid at the plan's pixels as asked; the plan's kilometres read as if a pixel were ~0.8 km. Either the line or the text
      wants the owner's word before the recut.
- [ ] **The tubes' portals lie on the uncarved ground.** The Twins' sculpt is not on the map, so the mouths open wherever the
      model's ground is at the spec's points: the feeder's Strongbow portal is a ramp down into flat ground (a pit mouth). Its SE
      Twin gasp climbed a steep flank as an open trench until the 2026-11-23 re-run's ground brought the ramp out on the flank
      below the mouth; it now stands 1 km south (px 1028,1506.5), where the ramp holds the flank. The floors are laid at a depth, so they follow the sculpt;
      the portals' points may want moving to the sculpted brows (the spec's `at`), data only.
- [ ] **Up to 630 m of rock over a tube.** The floor keeps its 8 % grade under the uncarved ridges, so A1 and A2 run deep
      under the Godthrone's shield ramp in places; skylights are only drawn where the cover is under 60 m.
- [x] **The Hall of the Tally-Marks was drawn lower than its floor** (verify "along the walk the drawn floor is under the
      walker's feet", 2026-11-30: at -353,990,-209,979 the drawn floor 4,100.38 m for feet 4,101.1). The plan's floor there is
      flat at 4,101.135 m; KCAVERN joins the hall's void to the tubes through it by a smooth minimum (blend 6), which sags the
      drawn floor to 4,099.4 m where a tube's floor meets it. Fixed 2026-12-01 (the owner: "walker read drawn floor"): within a
      hall's reach the walker stands on the floor as drawn (core/world 42k `WTUBES.walkFloor`, the void's lower face on the
      cavern's own field), and the verify's end check reads the same floor. The walk and the drawn-floor samples pass.
- [ ] **The tubes have no fixtures yet.** The Hall of the Tally-Marks is a hall with its roof crack; its carved cistern, the
      guides' iron torch brackets and the curb-ledge causeways' cairns are not drawn. No hazards (core/hazard) in the tubes (W5).
- [ ] **A square of tube costs ~170 ms of meshing** (1 m cells), spread over the frames at 5 ms a frame; the feeder's cliff
      portal, with seven holes, ~2 s. Running at Shift speed underground stays ahead of it; flying fast through a tube can
      outrun it (the far end of the streamed tube shows the dark).
- [ ] **The tubes are not in Godot yet.** The plan is data (42k) and the shape is KCAVERN's (its export and load); the
      drawing (88k) is the preview's. A Godot region would plan the same records and mesh the squares from KCAVERN's export.

- [ ] **The Landing's river is dry ground** (Gihon's site, 2026-11-22; `settlements/gihon/KNOWN_ISSUES.md`). The world's Nahr
      ash-Shalālāt starts at its first model point (px 932,1598), 2.8 km inland of the world's lake shore, so the Landing's two
      banks face dry ground where its 180 m channel should run. The plan leaves out the 6 of its 430 laid records that want the
      water (the ferry, the two river barges, the north pier's two root runs) or stand in the lake (one house): the scale-model
      session's queue (carry the outlet's line to the lake), then a rebake.
- [ ] **The Alph's upper three hamlets have no road** (Gōrj-Phuṭ, Hil-Ṭī, Phērī: `road: false`). The Alph's last 45 km on the
      world are a trench: the river's bed lies flat at -2,051 m from px 916.5,1544.5 to the lake, 366 m under the lake's surface
      (Mēḍō stands about 370 m under it, Wēyar 130 m: the carve floors `settlements/gihon/PLAN.md` section 1 queued for the
      scale model). Their roads hairpinned out of it, the legs 30-60 m apart, one leg's cut and fill lifting the ground under
      the next (26 stations up to 17 m off: the highways check). Their roads come back (drop `road: false`, rebake) with the fix.
- [ ] **Lāiṭwāl's road from farm-1 hairpins with its legs 10.5 m apart** (`slaitwal0001/road/0`, the highways check since
      2026-11-30: 3 stations off the ground, the worst 17.57 m at -324,888,168,142). Its station 264 (1,592.05 m) lies 10.5 m
      from its own station 240 (1,552.14 m) 24 stations back: the two legs' banks clash (ROADS bounds the ground between every
      segment's cut and fill and takes the middle where they cross), so the ground there is ~18 m under the upper leg and
      over the lower. The check skips a road's own stretch only more than 40 stations away. The same class as the Alph's
      hamlets' roads below; the router keeps no spacing between a switchback's legs. The road's line is the owner's call
      (`road: false`, the farm moved, or a leg-spacing rule in core/world 42, which moves every region's plan).
- [ ] **Gihon's customs house is a massing box**, and the ring's and the Alph's wayside shrines and apiaries pending boxes: the
      page's kit bundle takes `kits/xanadu/extra` 88d and 88f, not 88g (its works pieces are keys the village rows lay: the page
      would size them and the bake not). They draw when `extra/` folds into the kit's `src`.

- [ ] **Most of the region grows nothing.** Only the Xanadu and Oidong overlays have kits here. The High Rift
      (21,261 px), the Godthrone's flank, the rift rim, the twins, Opal Valley and Godshearth are bare ground for now
      (`PLAN.md`, "What is left" 1).
- [ ] **The links between the towns are not laid.** Erehwon–Qiblai (415 km) and Qiblai–Longsong (568 km) are in
      `plan/sites.json` (`links`), but the build leaves them out of `WORLD_DATA.roads`. Laid, their fill buried a carved
      river channel at (-569 km, -70 km), near Theodiga: 27.6 m of road over the ground and a dry river station. The
      world has no bridge yet.
- [ ] **The Xanadu overlay's green is a wrapper.** core/world 41 has no style for the 'xanadu' overlay (it takes the desert's),
      so `src/43-world-xoh.js` re-colours `WORLD.ground` there by wetness. The land is still shaped as desert (terraces at
      55 m steps). The core fix is parked in `TODO.md` ("Ride along"). The High Rift, Godthrone, twins and the other
      kit-less overlays are still the desert's red.
- [ ] **The Xanadu kit's lake shore does not grow.** The kit reads its shore from the ground's absolute height (`Z.h`
      between 2.5 and 10 m, its page's lake at 0). In the world that is the real height, so `Z.shore` is 0 and its
      shore and river-mouth stands are missing.
- [ ] **The Xanadu kit's pass table is a copy.** `src/49-world-xanadu.js` copies the kit's `pass(...)` calls (31 passes
      and the diversity pass's 3). When the kit changes them, this copy does not follow; the kit should carry
      `XANADU.PASSES` as Oidong does. Its fairy rings, hornbeam arches and enchanted grove are not passes and are not
      placed.
- [ ] **No pale flats in the Oidong Valley.** The kit's `flat` field is 0 everywhere (`src/43-world-xoh.js`), so its
      flats and their plants (cloud pines leaning, peyote, stone-blooms) do not grow.
- [ ] **Tiles are slow to place.** Measured 2026-11-11 (RTX 5060, a 5 x 5 block south of Erehwon): 99 ms a 512 m tile,
      43 % of it `WORLD.H`, which the Xanadu kit's `zones()` asked for every candidate though few passes read it. It now
      reads it lazily (`biomes/xanadu/src/55-biome-xanadu-trees.js`): 55 ms a tile, with the same 15,814 records (hash
      `ebd78a8d`). Settling the start view places its 95 tiles in 6.6 s, down from 11.6 s. What is left: the kit's
      fields and fbm per candidate, and the per-tree checks in core/world 85 (`WORLD.H`, `townW`, `roadD`). A cheaper
      ground read during placement would be core/world's change and would move trees slightly.
- [ ] **The villages stand at given bearings.** They are 6 to 12 km out round the towns (`src/48-world-site.js`), each
      searched for good ground within 3 km. busy-keller's hinterland survey, lifted into core, would place them by the
      land's fitness. They have no farmland yet.
- [ ] **The villages are not on core/simulation.**
- [ ] **Farmland is a reading, not a crop map.** The resources panel's farmland is warmth x water x flat x soil from the world's
      fields (core/world/49r-world-resources.js `farm`); it does not ask kits/crops what grows there (no climate-to-band
      mapper exists yet) and the scale model has no soil layer.
- [ ] **Proposals live in the browser until they are sent or exported.** `93-world-propose.js` keeps them in localStorage
      per region; clearing the site data loses unsent ones.
- [ ] **The world holds none of Erewhon's own relief.** The page (`settlements/xanadu`, target erewhon) faces as the world
      does and stands with its centre on the pin, unturned (`ER_WORLD`, the owner, 2026-11-11), and its shore runs within
      ~250 m of the world's. But the world's 1:1 ground there is the model's 2 km cells smoothed: a 4 % rise from the shore,
      no 90 m cliff, no palace plateau. Only a bake of the page's ground into the world as a town grid would give it that
      (`openworld/isle-demo/src/48t-world-towns.js` does this for the isles' towns); nothing here does yet.
- [ ] **The landform stamp is this region's, not core's.** `src/44-world-landforms.js` chains on `WORLD.landHook` after
      core/coast's `44c` (merged 2026-11-15), which also takes the islands into its coast field (`KCOAST.build({islands})`)
      for their beaches and cliffs; both read region.json's `landforms`. Lift the stamp into core/world or core/coast when a
      second region has landforms; the verify's island check catches a hook that does not chain.

- **The pitched camps (2026-11-23; on core/world since 2026-11-24, Stage 8 T26; settlements/xanadu/WORKS-PLAN.md W2).** The
  Golden Tears' camp (`WORLD_CAMPS` in `src/48-world-site.js`, `SITE_SPEC.camps`; site `stearscamp01` in openworld/SITES.json) is
  laid by core/world's `KWCAMPS` (`core/world/48w-world-camps.js`; this region's `48t` and `88t` are gone) with the Sultanate's
  people and window registered in `src/48c-camps-xanadu.js`, and baked into `plan/sites.json` (format version 2). The plan made
  now (2026-11-24, `core/world/bake_sites.py`) lays it in the cut: 28 tents, none short, 4 sluices in the bed, 6 pits, 3 heaps,
  122 people for the tune's 120, the boxes from the Tents kit's table. **The baked file is version 1 until Phase C rebakes it**
  (`python3 core/world/bake_sites.py xanadu-oidong-highrift`); until then the page plans the camp at load from `WORLD_CAMPS` and
  verify's "the baked plan is the plan made here" reads STALE. The tents are massing in their dress's colours until the page
  carries the Tents kit's bundle (`kits/tents/tents_bundle.py`: 88s then draws `TNK.proto` near the camera).
