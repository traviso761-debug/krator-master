# Known issues — Dalab

Open items are `- [ ]`; `build.py` prints them. Close one by ticking it and
saying what fixed it.

## Building kit (round 1)
- [x] (2026-10-15) Dalab on core/host (ROADMAP.md section 10, step 5; core/host/README.md): the camera, the controls, the walk (F,
      9 m/s as before), the frame loop, the panel, the probe's frame, the inspector (I hover, a click: core/tags records), marks (P,
      they replace the polygon tool) and the minimap (M) are core/host's, as on Iziz (host.FULL without core/space and core/edits).
      `src/92-camera.js` and `src/00-head.html` are re-vendored from Iziz (only ui, uiButton, setView, Labels stay); `src/99-start.js`
      is the take (FRAME_HOOKS as before, f(dt, ms), in a tick subscriber; a preset's seventh element, the hour, set by onView);
      `src/91t-dalab-tags.js` reads REG into KTAGS.page (98 records on the set, 3,377 on the city; 0 unknown). Proof: verify.py
      --assert passes the same six invariants on both pages (the city's draw calls at its camera 178 before, 182 after: the LOD
      queue, below). The scene census at four views: the set matches the old page exactly (two old runs match each other too);
      the city's old page differs from itself at three of four views (the biome's LOD meshes, 3 to 5 names), the new page by 2 to
      14 names, all core/lod's time-budgeted proxy queue; with `LOD.flush()` before each count, two old runs and the new page
      match exactly at all four views. Hostcheck: the inspector names "The God — the Ancient lab" and "Round earth hut (peasant)"
      from their records, minimap and marks work, the error panel is clean. **2026-10-18:** re-proven on main (a rebuild
      reproduces both committed pages bit for bit, the baseline rows unchanged; `verify.py --assert` passes on both) and the
      docs reconciled (ROADMAP.md section 10, step 5; `core/host/README.md`, "Used by"), which the port's commit had left behind.
- [x] (2026-10-15) 'dalab' is not a core/tags culture: `91t-dalab-tags.js` gives Dalab's records culture null and style 'dalab', the castes
      (peasant, noble, priest) as wealth (poor, rich, rich) with the caste as the role, an embassy's guest as its role ('embassy:voth'),
      the lab's `ancient` as state reclaimed. When core/tags takes the culture (with its test and golden), map it there and drop this.
      2026-10-20: done. core/tags takes `jimjam` and `dalab` as cultures with no catalog furniture set (`VOCAB.noCatalog`, `test-tags.js` 23 cultures; golden and `ktags.gd` unchanged: they hold the uid only); the records keep culture 'dalab' and the style line is gone.
- [x] (2026-10-15) TICKS still runs nowhere: 69-mat-salvage.js's fire flicker (a tick reading the Ancients camera's NIGHT) is not handed to core/host, as it was never run by the old camera either. - 2026-10-20: handed over (`ticks:TICKS` in 99-start.js; `var NIGHT` defined there), so `FIRE_T` runs and the flame cards flicker. NIGHT follows `DNIGHT`, so the fire lights come on at dusk.
- [x] The mound is a real mesh, one draw call each. **Round 3:** every mound and
      ring bank goes into `DMOUND_GEOS` in world space and `94-dalab-light.js`
      merges them into ONE mesh (`window._mounds` counts them).
- [x] Mural frieze facets proud at their ends. **Round 3:** facets every 1.5 m
      (was 2.1) and 3.5 cm off the wall; not visible at eye level.
- [x] Windows and doors on a drum sink at the corners. **Round 3:** openings on
      a round house stand 6 cm out from the wall face.
- [x] `dnGiant` arms are tilted cylinders. **Round 3:** hands added (a ball at
      each wrist); the life layer still replaces the figures.
- [x] The Halls' pylon cables are straight. **Round 3:** `dnCable` — six
      segments of a parabola with sag.
- [x] The ring bank's lathe has no end caps. **Round 3:** the revetment blocks
      are 2.2 m thick and 6 % wider than the bank; nothing shows.
- [x] Night: The God's light and the fires do not light the ground. **Round 3:**
      every God-post and God-lamp lays a radial glow card on the ground (the
      fire pits already did); the hemisphere light is blue at night.
- [x] The Ancient lab dome is not in this repo. **Round 7:** vendored into the city
      target as `63-anc-dalab.js` and placed at scale .4.

## Round 2
- [x] Palace mound stair ran through the terraces. **Round 3:** rebuilt — each
      terrace has its own landing with a balustrade; an axial flight to the
      first, paired side flights on solid stone walls between the rest, and up
      to the plateau (`dnFlight`, `dnBalustrade`).
- [x] Halls wing pipes unsupported. **Round 3:** iron trestles under each run.
- [x] Windmill sails static. **Round 3:** the sails are two merged meshes in a
      group (`DWIND`) that the frame loop turns; two draw calls per windmill.

## Round 3
- [ ] Garden beds are flat turf boxes cut into the turf lathe: at the bed's
      inner edge the mound surface rises through the box, which reads as the
      cut, but from directly above the two turf textures meet at a hard line.
- [ ] The biome's garden plants are placed at an explicit height; on a world
      with real terrain the palace builder still hands them the mound profile,
      so they will sit right, but a bed on a slope steeper than the mound's
      would need its own retaining depth.
- [ ] Biome draw calls: +22 for the lowlands items and buckets, paid once per
      page whether one palace or a whole settlement is planted.

## Round 7 — the settlement
- [x] The lab's own hypertree overgrowth. **Round 8:** the wrapper sets
      `BIOME.lush=0` (no kit trees or moss) and the biome mask lets the lowlands
      species root inside the ruined wall at .55, with the domes as obstacles
      (`LAB_OBST`).
- [x] Roads paint-only. **Round 8:** a centre-wear stripe and a rut line on the
      highway and avenues, a wear stripe on streets. Still paint: no kerb
      geometry (the roads are packed earth, so none is wanted).
- [x] Channels straight. **Round 8:** every channel is resampled every 25 m with
      a sinuous offset (the main channel up to 18 m).
- [x] Agents through buildings. **Round 8:** verified — footprints are painted
      into the mask after placement and the audit reports 0 overlaps and no
      house corner on a street; agents stay on the road graph.
- [x] Night. **Round 8:** verified from the night plaza shot — the terrain and
      the biome's floor are lit materials and go dark with the hemisphere.
- [x] The horizon. **Round 8:** an annulus from the map edge to 9 km painted with
      clearings of strip fields in forest, and ~1 900 far-tree blobs in one
      mesh; the KratorSky dome above it (giant, rings, sun, stars, moon).

## Round 8
- [ ] `targets/city/63-anc-dalab.js` deliberately drifts from
      `../ancients/src/64-dalab.js`: a wall gap where the oak avenue enters
      (`LAB_WALL_GAP`) and a narrower, higher bite in the great dome (w .11,
      y0 .10). Both lines are marked DALAB; `--vendor-check` says so.
- [ ] (ADAPTED, 2026-11-19) `src/70-hl-tex.js` is kept at Dalab's pre-Slavic-refactor copy alongside `71-hl-mat.js`, `71b-hl-motif.js`, `73-hl-carve.js` and `74-rep-dwell.js` until Dalab's Republican embassy re-vendors `kits/highlands`.
- [ ] The oak corridor rule keeps plots 22.5 m off every oak road's line, so
      a town the highway passes through loses its highway frontage; the second
      ring street and the extra radials make up the count.

## Round 9
- [x] The lab's ring of blocks. **Round 9:** a ruined wall of bays with gaps at
      the streets (`labWall`, `window._labWall`).
- [x] Buildings on the lab's apron. **Round 9:** the precinct covers the apron.
- [x] Live oaks hide the buildings. **Round 9:** madrone avenues; oaks sprinkled
      off the streets (`_oaks`).

## Round 10
- [x] Two overview shots showed a flat cream bar the width of a landmark label
      under the "Scribes' hall" label. **Round 10 (merge to main):** it was the
      misaddressed label-atlas cell that Iziz upstream fixed (whole atlas
      cells); `93-labels.js` re-vendored, the bar is gone (`shots/c16`).
- [x] The placed count differs by a few between runs of the same build (875 /
      882): something in placement or the biome reads an unseeded source. The
      audit is clean either way. **Fixed (Oct 2026):** not a PRNG — the GPU. The
      buildable / class masks are 2048 px canvases whose anti-aliased road and
      footprint edges `canBuild` thresholds at 235, and a GPU-rasterised 2D canvas
      draws those edges differently from Chromium's CPU rasteriser: forcing GPU
      canvas rasterisation reproduced 882 (main 528) against 875 on the CPU.
      `85-city-paint.js` now creates the ground, mask and class canvases (and the
      horizon map in `90a`) with `willReadFrequently`, which keeps them on the CPU
      rasteriser everywhere: CPU and GPU loads both give 875, the same placement
      hash and the same mask hashes. (34-kitdefs' leaf card still uses
      Math.random, but only for its pixels.) **Replaced (2026-10-05):** the mask and
      class grids are core/mask (`KMASK.canvas`, hard-edged, no canvas at all) and the
      far forest keeps off the fields by a list of field discs; placement went from
      3349 to 3378 records, the same on GPU and CPU canvas loads (`core/mask/README.md`).
- [x] `verify.py --views` splits on commas, so a preset whose name holds a comma
      (the set's row presets 'Town types — row, stacked house, well, tower' and
      friends) cannot be shot by name; the eye-level presets cover the types.
      **Fixed:** `parse_views` takes `|` or `;` as exact separators, and with
      commas rejoins pieces that spell a preset's name (every verify.py).

## The vendored biome (Oct 2026)
- [x] (2026-11-03) **The biome is read in place** under the names `src/86-bio-*` had: `core/biome` (10, 20, 30, 40) and
      `biomes/swlowlands/src` (species, trees, floor, dress, assembly); src/ keeps no copy. The copies were the core and kit
      before the `BIO.kit` hooks, the harvest data (`SWLOW.HARVEST`, the figs) and the dressing's runtime LOD. `verify.py
      --assert` before and after: the set page and the city page each pass all 7, none fail.
- [x] (superseded by the entry above) The swlowlands biome is vendored as `src/86-bio-*`. Its core moved to `core/biome/` (one copy
      for every kit) and the kit gained `BIO.kit` hooks, so `--vendor-check` reports the core and the
      hooked fragments as drift. The kit's geometry is unchanged (mesh fingerprints, `core/README.md`).
      Re-vendor, or read `core/biome` through a `CORE_BIOME` list, when Dalab is next rebuilt and verified.
- [x] (2026-10-06) The vernacular MAT keys and dMosaic take the material library (materials.json; src/88y-dalab-matlib.js through core/materials/record/26-matlib-bind.js). The murals, banner and rammed earth keep their painters. verify --assert passes, as before.
- [x] **The Highlands families take the material library** (2026-10-06): logs, scale, rubbleW, bamboo, bmat (materials.json; tint.colour keeps the
      warm ones warm). ?mat=proc shows the old look.
- [x] **Dalab's own patterns take the material library** (2026-10-06): the four murals (planes alias the box families), relief-squares,
      relief-tile-teal, the harlequin checker, god-panel-a, the mosaic and the banner card (88y gives it its alpha test). The lizard mural
      set stacks three lizard bands where the procedural frieze had one. dRammed, dTurf and dTile stay procedural. ?mat=proc shows the old look.
- [x] **The Voth embassy takes the material library** (2026-10-06): vpTile (roof.tile), vpBanco (earth.banco), vpMosaic (patterns/dalab/mosaic).
      vpBanner stays procedural (banner-hung is plain cloth: the device would go). ?mat=proc shows the old look.

## Voth census trades (2026-10-19; closed 2026-12-05 in PLAN-REVAMP.md D-R9)

The table `DALAB_TRADES` in `kits/dalab/src/77-dalab-trades.js` sets each of the Voth city's 44 census trades against this build's buildings (32 carried, 0 partly, 0 gaps, 12 na of 44). `tools/check_trades.py` and verify.py's `voth-trades` assert check it:

- [x] bakers: `dalab_bakehouse` (`74f-dalab-census-trades.js`, D-R9)
- [x] butchers: `dalab_butcher` (`74f-dalab-census-trades.js`, D-R9)
- [x] brewers: `dalab_brewhouse` (`74f-dalab-census-trades.js`, D-R9)
- [x] tanners: `dalab_tannery` (`74f-dalab-census-trades.js`, D-R9)
- [x] shipwrights and boatbuilders: `dalab_boatyard` (`74f-dalab-census-trades.js`, D-R9)
- [x] guild officers and clerks: `dalab_guildhall` + `dalab_scribes` (`74f-dalab-census-trades.js`, D-R9)
- [x] priests and undertakers: `dalab_funerary_court` (Court of Return) + `dalab_temple` (`74f-dalab-census-trades.js`, D-R9)
- [x] fishers: `dalab_fishdock` (`74f-dalab-census-trades.js`, D-R9)
- [x] miners: `dalab_minehead` (`74f-dalab-census-trades.js`, D-R9)
- [x] quarrymen and masons: `dalab_quarry` + `dalab_capstan_yard` + `dalab_earthyard` (`74f-dalab-census-trades.js`, D-R9)
- [x] dairymen: `dalab_dairy` (`74f-dalab-census-trades.js`, D-R9)
- [x] swineherds and duck keepers: `dalab_fowl_yard` (`74f-dalab-census-trades.js`, D-R9)

The `na` rows (sea trades on a landlocked build, trades the lore does not hold) are in the table with their reasons.

## Vendored port pieces behind Iziz (2026-10-20)
- `src/75-port-embassy.js` and `src/76-port-chapterhouse.js` drift from `settlements/iziz/src` on purpose. Iziz's copies now
  call `vnStoop` (its 69e5, which Dalab does not take) for the doors' stoops, and turn the embassy's flank stair. One fix
  is worth porting by hand: Iziz's `vpArchGeo` draws the porch arches' opening as a notch in the outline. Dalab's still
  draws it as a hole on the outline's foot, which the triangulator fills with a bar across the doorway.
## The ride-along rebuild (2026-11-10)
- [ ] **`dalab.html` fails the universal `instance-cap`**: `swlowlands/glossy` places 282,687 instances, over the 250,000 default,
  with no `capWhy` (`BIO.capReport`). The rule came with f4fe755f (2026-11-09), which also rebuilt this page; the page has not
  changed since but for core/host's probe flag (2026-11-10), so this is the city's dense oak and fig crowns meeting a new check,
  not a regression. Either Dalab declares a cap with its reason for the lowlands' glossy crowns, or the crowns thin. Everything
  else passes (`verify.py dist/dalab.html --assert`, SwiftShader: 18 pass; `dalab-set.html`: OK, 19 pass). The vendor check
  also still reports drift against the Vernacular (`69b`, `69c`), Iziz (`91-probe`, `93-labels`, `75`, `76`) and the Highlands
  kit (`71`, `71b`, `73`, `74`), none of it the biome's: the deliberate ones are recorded above; the rest is a re-vendor to read
  diff by diff.
