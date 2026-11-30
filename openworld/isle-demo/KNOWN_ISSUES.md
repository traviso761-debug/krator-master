# openworld/isle-demo: known issues

- [ ] **2026-11-30: no salt village** (`verify.py --assert`: "hamlet-salt: no salt in the patch"). The NW pan under Kautoa
      still has salt crust (the world's `salt` and the isles kit's `pan` up to 0.31 over 32 of the patch's 250 m cells, gather
      salt over 0.25), but every one of those cells now lies at -1499 to -1506 m, at or under the Ring Sea's level (-1500 m),
      so the survey's dry test (water over the land less 1.2 m) drops them all. The overlays did not do it: the pages built
      before them (e2539e56d) and before the climate re-bake (its parent) fail the same way, from the same cells; the coast's
      shaping of the land at the level (core/coast, 44c) is the likely cause. The fix is to keep the pan dry (a coast keep
      over it, as Nephtos's) or to move the survey point to dry crust, then re-bake the roads (`python3 bake.py roads`):
      the 2026-11-30 bake routed 23 roads, without the salt village's.

- [ ] **2026-11-29: the error panel refuses swbay's `bloom` card** ("card bloom (card.flower.bloom) on item bloom draws its
      whole sheet of 2 plants on every card: give it a cell"), so `verify.py --assert` stops at the panel before its checks.
      Not this region's: swbay's pack slot `bloom` (biomes/swbay/tex/pack.json) has `plants: 2` and no `cell`, and the
      swbay kit defines the item at load. The committed page from before the new overlays (e2539e56d) shows the same panel.
      The fix is upstream, as Stage 8 step 24 (e867d4e38) gave eastabyss' bloom check_cells' cell `[0.495, 0.022, 0.97,
      0.976]` on the same image: then `pack.py swbay` and a rebuild of every build that reads swbay's pack.
- [ ] **2026-11-29: the NE rim's savannah lays no floor.** The 5.1 overlays put the abyssal savannah on the NE rim
      (src/49-world-absav.js); like pinnacle's, its entry has `floor: null`, and the isles kit's floor gives way there by
      the overlay's weight, so the rim's ground is bare between the trees. A savannah floor entry (its 60-biome-absav-floor.js
      as a world floor) is the next step.

- [x] **2026-11-09: the GPU verify's flora checks read empty** (seeding "tile -14,2: empty", 0 records rooted, spaced, clear).
      No kit was at fault. The world's checks (`_api.hostChecks`) read the tiles round the camera, and the camera was
      still at the start view. That view comes from little-demo: "west of Shade". This region has no Shade, so it falls back
      to (-6000, 2500), 1.6 km deep in the Ring Sea. `verify.py` now sets the view over Kautoa and settles before
      the world's checks. Checked there: 269,676 records, seeding identical in three orders, 25,313 trees spaced. The page
      opens at Kautoa since 2026-11-11 (`WORLD_CONFIG.start`, 697e900ac).
      **Reported again 2026-11-15** (BUGS-2026-11-15.md S9, "fail headless with 0 records, origin/main's page too"): that run
      used `claude/isle-sim`'s copy of this verify (its tip 2026-11-02), from before the fix. On origin/main 9cc8bd104 the
      GPU verify (cloud lane vast4) passes all four: 309,397 records, tile 76,-117 2,880 records identical in three orders,
      25,313 trees spaced, none on a road or in a town. The verify now fails once, by name ("the flora round the camera is
      built"), when no flora tile holds a record before the world's checks run, instead of four flora checks reading 0.

- [x] **The towns' buildings read washed out next to their kits** (the owner, 2026-10-20, on the Governor's House). Two
      losses, both in the flatten every town piece goes through (settlements/isle-demo 58), so the city page had them
      too: the kits' per-instance colours were dropped (the fix from origin/main c31288c2f, taken here: every part
      carries them as vertex colours), and the Vernacular's world-unit tiling was lost (the hook tiles by the instance's
      scale, which the flatten baked away; now baked into the uvs). Both Godot cases cut again. Checked after: the Iziz
      Vernacular's buildings all matched their kit; the Beast Riders' own (stable, byre, rookery tower) needed their kit's
      triplanar detail maps too (settlements/isle-demo KNOWN_ISSUES), which the merged material now samples as well.
- [ ] **Over Kautoa the world's flora now outweighs the town** in some views (2026-10-20): from 260 m over the
      ceremonial centre, 4.9M of 7.6M triangles were the world without the town, once enough flora tiles had streamed.

- [x] **The Islanders' pieces tiled their textures 1.5x denser here than on the city page** (2026-10-20, found by M7's
      export comparison; fixed the same day). The scale here was the kit's own: `kits/islanders/materials.json`, which the
      kit's page reads (`TILE[k]` from `KMAT.packed('islanders', k).scale`, e.g. patWeave 1.6 m). The city page drew the
      kit without its pack: each Beast Riders town sealed in the CAT bundle (`kits/beast-riders/towns.py`) carried its own
      `core/materials/record`, whose last line set `window.KMAT`, so CAT replaced the page's KMAT and every pack
      registered before it. The city page loads ISK after CAT, so the kit fell back to its untextured keys and its
      painted sheets' canvas stand-ins (`28-is-paint.js`, patWeave 2.4 m); this page loads ISK before CAT, but lost the
      biome kits' packs and the Islanders' to the same swap (the export saw only `mavs` and `iziz`). The seal now keeps a
      town's KMAT and TEX in its closure and hands its pack to the page's KMAT. With every pack on the page, the export
      finds each material in its own kit's pack (`settlements/isle-demo/src/62` `ISLE.libraryOf`, from the pack `58`
      notes on each piece's materials), so the Islanders' maps go to Godot by reference, not as PNGs. Kautoa's export at
      `?town=Kautoa&simAt=362` (box 320,780,820,1220) now hashes the same on both pages in items, materials, buckets and
      textures (seen in the browser pane: items `5a5a30aa9dbc18b1`). Its city section still differs: this page exports one
      town's plan (the city page exports both), and the plans carry their timings (`stats.ms`). Stage, atmosphere and
      water are the world's own. Both Godot cases were cut again from the city page and pass `isle_test.gd`.
- [x] **The towns lived in** (2026-10-20, `88c-world-life.js`): the sim on the world's clock, the citizens near the
      camera, the canoe line at its berths and under way on a sea route. Left: the world's light still ignores the clock
      (below).
- [x] **The frame rate over Kautoa** (2026-10-20): the town was 900 of the 1,016 draw calls and 7.4M of the 8.3M
      triangles (full pieces out to 520 m, 55 moored vessels of many meshes each, every town mesh unculled). Now an HLOD
      (README, "The towns' HLOD"): 380 calls and 3.1M triangles in the same view; then texture arrays for the full ring
      (README, "Texture arrays"): 172 calls. Left: the merged material leaves out the library's break-up noise (it keeps
      the specular), the baked colours are means (a textured wall reads flat
      at a distance), the arrays keep a CPU copy so they can grow (about 1 MB a layer and kind: some 85 MB for Kautoa),
      and each ring rebuild leaves its small bounds geometries to the collector (they share the pieces' buffers, so they
      are never disposed).
- [ ] **The export can miss a painted texture if it runs too soon after load** (2026-10-20, seen comparing exports):
      one of the Islanders' painted sheets (`tex:isle:png48` in Kautoa's case) has no drawable image in a fresh page and
      is written as `no drawable image`; a minute later it is there. `_texPending` does not count it; the export (and
      `harness.py export`) should wait for every map's image, not only the library's.
- [ ] **The towns' streets and massing read pale** under the world's light (the city page's colours, drawn under a
      brighter sun and another exposure): a tone pass on 60's colours for the world, or the world's light, is owed.
- [ ] **Catching up costs a few seconds of slow frames** after load (the sim from midnight to the clock's 11:30, at
      most 14 ms a frame while more than an hour behind). A saved day (the sim's state at a minute) would remove it.
- [ ] **One registry per town** (M7): each town keeps its city-page registry in its own frame (so ids and the export
      match the city page); the hamlets keep theirs. A region registry in world coordinates is still to do.

- [ ] **The world's light ignores the clock** (2026-10-19). `core/clock` runs here now (the hamlets' felling reads it), but
      the sun (`HOST.SUN_DIR`) and the atmosphere (`ATMOS.init`'s `hour: () => 11.5`, little-demo's `core/world/83-world-water.js`)
      are still pinned at 11:30. Moving them onto `HOST.clock.hour` is a change to `core/world/` (little-demo is deprecated).
- [ ] **The hamlets were seen in the browser only at the lumber village** (2026-10-19). The salt village, the mine and the
      ranch are checked by their data (`verify.py`'s hamlet check), not yet by eye.
- [ ] **The lumber village's stand is nearly all saplings** at the default felling rate (`core/hamlet/PLAN.md`, H4): a
      tuning call for the owner.

- [x] **The climate classes stepped along the 2 km pixel grid** (2026-10-15, seen from above in the site planner): the
      class weights (43-world-isles.js `classWeights`) now blend the four pixels round a warped point between their
      centres, so a boundary bends. The ground's colour and the flora's class weights both follow; the checks pass again
      (184,431 records at Kautoa).

- [x] **The flora** (P3b, 2026-10-15): the isles kit in the world through `RINGISLES.world()`, one entry per registry.
      little-demo's flora tiles now carry every `WORLD.FIELDS` field, and a kit without a floor lays none (both no-ops
      for little-demo).
- [ ] **The floor is sparse** next to the kit's own page: the world tiles 32 m patches of `buildFloor`, fewer plants
      a patch than the showcase lays. Tune the patch density or the kit's floor weights.
- [x] **Shallow-water flora** (2026-10-15): seagrass and coral heads, placed by `inWater` passes in their depth windows.
- [ ] **Flora tiles are slow with the water passes**: a 512 m tile takes up to about 16 s to fill near the coast, and
      the frame rate drops while the tiles fill. The seagrass pass (cell 4 m) is the heaviest.
- [x] **The coast as terrain** (2026-10-15, `WORLD.landHook`): lagoon, reef crest with passes, fore reef, mangrove
      flats. little-demo's height function gained the opt-in hook (null there).
- [ ] **The lagoon and the reef do not show through the water** near the camera: core/water has no depth absorption
      yet (ROADMAP section 9). They show in the surf on the crest and from above, where the ground's sea colour
      reads them.
- [x] **The geyser fields** (2026-10-15, `89-world-geysers.js`): laid at start, built per site when the camera comes
      near. Only the 14 vents of kind `geyser` count; the two without a kind are skipped.
- [ ] **The geyser sites' ground is a little yellow** next to the geyser kit's own page: the savanna's ground shows
      through where the sinter paint fades. The sinter's tone was turned down once (it read too bright).
- [x] **The sea at every height** (owner, 2026-10-15): the ground under the sea is coloured by its depth, so beyond
      the water window round the camera the sea still reads as sea. A lighter band shows where the window ends,
      seen from 260 km up.
- [ ] **Headless verify fails on this machine** (2026-10-15). SwiftShader throws "Cannot read properties of null
      (reading 'trim')" compiling the sky's capture (`ATMOS.skylight`'s PMREMGenerator, called from
      `core/world/83w-world-seas.js`), so the page stops at start.
      - **The same happened to little-demo's own page here, before it was deprecated, committed sources included.** It comes from this machine,
        not from this build.
      - **In the browser pane (a real GPU) both pages load clean.** The isle's checks and negatives were run there,
        and little-demo's checks read as they did (its one failing check, the highways, is in its own
        KNOWN_ISSUES.md).
- [x] **2026-10-20: the geyser vents draw through core/water.** `biomes/geyser`'s kit fragment (`65-biome-geyser-show.js`) now
      draws its springs and geysers with `WATER.spring` / `WATER.geyser`, so `build.py` lists `core/water/geyser/52-core-water-geyser.js`
      and `52b-core-water-geyser-draw.js` by explicit path after `core/water` 51 (with 20 and 50 and `core/rand` already present).
      Checked on a real GPU in the browser pane: 14 vents, 43 geysers and 62 springs build, the world clock ticks (`GEYSER.SHOW.t`),
      a geyser in its column phase erupts with spray, the console has no errors. Headless `verify.py` fails with the same
      SwiftShader `trim` error as before the change (identical output), so no new failures.
- [ ] **The jungle stands through a farming camp pitched live** (2026-11-09): a camp's shelters (88h, kits/islanders 70-ie-camp.js)
      and a founded hamlet's buildings are drawn where the sim puts them, and the ground over the parcels is repainted
      (TERRAIN.refresh), but the flora tiles already built there are not rebuilt, so the trees placed before the founding stay
      among the shelters until the tile is dropped and rebuilt (leave and come back). The baked hamlets are clear because
      `WORLD.clearHook` knew their ground before the tiles were built. A live clear needs the flora module to drop the tiles
      over a box as the terrain does; the camp should also fell what stands on its site (the felling of core/hamlet 40).
- [ ] Nephtos (48p, 88p, 2026-11-09): stand-in boxes on a placeholder radial plan, on the natural ground (no terraces, no
      land hook: its lots stand where the slope allows); its whole reach is cleared of flora, gardens and streets alike.
      Its thieves' guild (settlements/isle-demo 47c) runs in the sim and has a mark on the region map, but no landmark or sign:
      its tavern is a stand-in with no registry record in the towns' sense (verify checks the two Islander towns' guilds).
- [x] Nephtos's copper mine stood on the island's plateau (1,000 m up behind an escarpment 5 km inland) and its road ran
      100 m under the slope (a 104 m cut). Fixed 2026-11-10: a mine's spec takes `maxRise` (48), and the copper is worked on
      the foothills under the escarpment, at most 450 m above the town: its road 5.8 km, a 10 m cut. The router still makes
      no switchbacks, so a mine on the plateau would need them.
- [x] A drawn Nephtos's pale lot plinths and kerbs and its tent-like far massing (the Islanders' look): fixed 2026-11-10
      (settlements/isle-demo PLAN.md 15a, "The drawing").
