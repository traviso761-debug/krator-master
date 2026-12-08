# Krator Ancients — known issues

`- [ ]` items are printed by `build.py` on every build. Close one by fixing it
and ticking it, not by deleting it.

## No dark voids (2026-10-19, the Iziz openings round)

The owner: "remove all dark voids and make all windows, doors, and portals actual doors or windows/portals that have
transparency". In `src/34-kitdefs.js` (kit-local, as the old `MAT.dark` recolour was; core/materials is untouched):
`MAT.dark` is a room's warm plaster (the core behind a glass band, a room silhouette behind a window, a ruin's insides),
`archOpen` is a shut door in `MAT.ancDoor` (the Ancients' grey alloy), and `MAT.winIntact` / `MAT.winDead` are see-through
panes (a clear blue, a dusty grey). `77z-iziz-style.js`'s `MAT.izsGlass` is see-through too. What shows behind a pane is
whatever the builder drew there: a room where it drew one, the wall where it did not (no tower has rooms yet).
`77z`'s temple and arena read `IZS_HOLLOW` (`{temple, arena}`): a world that builds their interiors (settlements/iziz 78t,
78u) gets the temple without the core behind its upper glass band and with a doorway in its crown, and the arena with its
four portals cut through the shell. Without it they build as before. `IZS_HOLLOW.sky` does the same for the skyscrapers A-F
(`52-sky-abc.js` skyIx, skyDoor): their floor plates, soffits and skyRooms are left out (every rng draw kept) and a street
door is cut at each one's foot (and a core door on every storey of F), for a world that builds their storeys itself. The builds that vendor these two fragments (Dalab,
Highlands, Jimjam, Reed Lake, Xanadu, Ys) are behind until re-vendored; Iziz is re-vendored.
`73-police.js` and `89-lab.js` read `IZS_HOLLOW.police` and `IZS_HOLLOW.lab` the same way (settlements/iziz 78v, the two
guilds' interiors; Iziz sets them for the guild's call only): the station's hex block and the lab's six storeys are drawn on
lines through their windows (`gridAt`, `policeShell`, `labSkin`), the windows and the front door cut through, the windows
clear, the lab's arcade glazed, no core and no rings of rooms inside. Without it they build as before (the same stream:
the lab's light rings are drawn and dropped, not skipped). Ys and Screamers vendor both fragments and are behind until
re-vendored; Iziz is re-vendored.

## Real doors and real glass (2026-11-03, core/door)

The second pass on the owner's "remove all dark voids ... actual doors or windows that have transparency", now on core/door
(`src/8zo-anc-open.js`; build.py reads core/door's 10, 20 and 90 into every target). What each page had before: the window
items were solid extrusions in a see-through material (four layers of glass over the shell: an opaque blue plate), the
dead ones dusty plates over the bare wall; `archOpen` a shut alloy door with no record; the arcologies' own arches (Darco,
Plymouth, Arcube, Trigon, Arcoindian I/II) and their void materials (the `*Void`, `*Dim` items and the merged void liners
behind holes, the monolith's arch windows and oculi) near-black; `MAT.dark` a light plaster. Now:

- [x] Windows: one pane (KGLASS 'smoked', the Ancients' blue) before a room card (KGLASS 'room'), two intact windows in
      five lit at night; a ruin's window has its dusty pane in two cases in five and is an empty hole onto the room in the rest.
      (Checked 2026-11-04: the position hash lights 0.39 to 0.41 of windows on grids 1.5 to 3 m by 3 to 4 m, and of random points;
      it is not biased. A night view of an arcology looks mostly unlit because its arch openings, the `*Void` items with no card,
      outnumber its windows.)
- [x] Doors: every arched door is a locked KDOOR record (a solid body: nothing behind it), drawn shut in the alloy (Darco's
      darker, on its near-black skin), its kind core/door's `blastside` (a heavy bi-parting plate: the record says what the door
      is, for Godot and a world that opens one); a toppled body's doors are not recorded (`ANC_OPEN.fallen`). The interiors target's
      partition doorways carry operable leaves (`anLeaf`: the Ancients' sliding glass panel, preset `slide`, KDOORLEAF style
      `glass`, a white frame round a blue light; E opens and shuts one within reach of the
      orbit's target or the eye: the camera's E lift still works anywhere else). `window._api.openings` gives the counts.
- [x] Voids: the arcologies' `*Void` materials and `MAT.dark` are the card's colour (the voids at two thirds of it).
- [ ] **The painted windows are not glass.** The arcologies' dwelling grids (Crescent, Monolith, Hill, Wheel, Ledge, Wing, Drum,
      Sky I/J/K, ...) are canvas textures, "zero triangles a window": their dark panes are painted, lit by an emissive map at
      night. Real panes there would be tens of thousands of instances a building; left as painted glazing at the megastructures'
      scale.
- [ ] **No rooms behind most glass.** A card stands for the room in every window; only the interiors target has rooms (and
      there the shells are solid: its building's entrance `archOpen` stays a locked door, the partitions' doors open).
- [ ] **No core/walk in the kit.** The interiors target's floors and partitions are kit instances with no walk records.
      A first audit (core/walk injected from the probe: each intact site's rooms as `KWALK.poly` floors, its unbroken
      partitions as blocks with their door gaps left open, flooded from the largest ground room): 1613 rooms in 8 intact
      sites, 100 reached. 735 of the rest are upper storeys, which no stair reaches (the plans draw none:
      kits/ancients-interiors KNOWN_ISSUES, "Stairs are not drawn"); the ground rooms left (the Watch's ring, the houses'
      rooms, the Reliquary's) are not proved either way, as the probe's own wall model (the plan's points, not the drawn
      kit boxes) may close a gap the drawing leaves. A KWALK registration made where 8zz-interiors.js draws (floors, the
      partitions' boxes, `KDOOR.walk` for the leaves) is the audit to trust.
- [ ] **Real voids left dark-ish** (the deep shade, not black): the merged void liners inside a sheared or fallen shell
      (the Wheel's tower cores, Sky I's broken shaft, the Ledge's cut), the Darco's recess backs and broken interior. They are
      the inside of a solid model seen through its hole, with no floor plates drawn; the shade stands in for them.

## Found by the split (pre-existing in the single-file kit)

- [x] **Seed collision: Library and Campus.** FIXED (civic QA, 2026-09-29): `buildCampus` is `reseed(9810+d)`; the build.py exception is gone.
      Was: `buildLibrary` calls
      `reseed(d>0?9801:9800)` and `buildCampus` calls `reseed(9800+d)`, so the
      two share a PRNG stream: the campus's decay pattern is a copy of the
      library's. Fix by moving the campus to a free block (9810). Whitelisted in
      `build.py: SEED_COLLISION_EXCEPTIONS` so the build stays green; remove the
      entry with the fix. Not fixed in the split round because it changes output.
- [x] ~~**Seed collision: Megastructure and Gate.**~~ Fixed in the civic QA pass:
      `buildArc` is `reseed(9820+d)`, and `SEED_COLLISION_EXCEPTIONS` is empty.
      (Ticked in domestic QA round 2.) `buildMega` uses `9995+d` and
      `buildArc` uses `9996+d`; they overlap at 9996. Same treatment — move the
      Gate to 9990 or push Mega down. Also whitelisted.
- [x] ~~Materials built inline instead of in `MAT`.~~ The bunker berm, House F's
      slope, the campus hill, the mega's root mound, the dam's spillway sheet and
      the kit's `slab` now use `MAT.mud/.turf/.rock/.spray/.slab`. They were flat
      untextured colour and washed out badly once the lighting had real roughness
      to work with. A few inline materials remain in ruin-only one-offs.
- [x] **Fixed (Oct 2026): `find_node()` finds node via `$NODE`, PATH, `/opt/node*/bin`, `~/.nvm`; `node --check` runs.** **`build.py` cannot check syntax.** `node` is not installed on this
      machine, so `node --check` never runs. `build.py` says so instead of
      claiming "syntax OK". The only syntax check this project actually has is
      `verify.py` reading the on-screen error panel — always run it.

## The Flatiron

- [x] `src/66b-flatiron.js`: a wedge-plan tower -- rounded prow, broad transom,
      stepped setbacks, cells and glazing on every level, lit galleries every
      fourth setback, an entrance colonnade on the transom, and a crowned top.
      Sized from one rule: width grows 0.536 per unit of length, a 15-degree
      taper each side, which is what lets it sit exactly on an acute corner
      instead of overhanging both edges of it. Designed for the Screamers'
      Hexahedron and brought back here intact as a type in its own right.
- [x] ~~Decay 2 shortens it but does not topple it, unlike the other towers.~~
      Towers QA round 1: broken at the 8th setback, the upper storeys lie on the plain (`Toppled Flatiron`).

## The Hotel — what was overhanging what

- [x] ~~**The sky-lobby lens floated 59 m up over the pool deck.**~~ A 44 m
      glass dome placed at local `z = R*.3-R*.7+10 = -26`, which is 20 m clear
      of the inner edge of the top slab with nothing whatever under it. It
      survived because **both of this type's camera presets looked at the
      convex face**, and from the south the building is directly behind the
      lens, so it appears to sit on the roof. It now stands on a drum on the
      mid-radius of the highest surviving slab, sized to fit it.
- [x] ~~**Thirty-six ten-metre hedges hung in mid-air.**~~ The garden planters
      on every even terrace sat at `R-depth(f)-4`, four metres inboard of the
      inner edge of the very slab they stand on, the highest of them 50 m up.
- [x] ~~**Every back wall was detached from the terrace above it.**~~ The wall
      of storey f stood at `R-depth(f)+1` and the slab over it began at
      `R-depth(f)+1.9`, so each wall head finished 0.9 m short of what it was
      meant to carry — a continuous open slot, 165 m of arc, on thirteen
      storeys — and the 1 m of slab inboard of the wall was a lip over that
      slot. The three radii are now one chain (`wallR`, `deckR`): a wall stands
      on its own slab, the slab above laps 1.2 m over it, and the 3.1 m of
      terrace that leaves carries a parapet and the planters.
- [x] ~~**In the ruin a storey could survive with its support gone.**~~ `gone`
      was rolled independently per level, so 14 could stand on nothing with 13
      missing. One `cutTop` now takes everything above it.
- [x] ~~**The court elevation was thirteen storeys of blank brick.**~~ The
      convex face has a full curtain wall and the concave one had not one
      opening. 24 windows a storey.
- [x] ~~**The lens is now too small for the idea.**~~ Towers QA round 1: a 105 m glazed barrel vault on the top slab. A sky lobby on a 165 m
      crescent wants a long pavilion following the arc, not a 14 m cupola; the
      top slab is only 12 m deep, which is all a 1.9 m setback per storey can
      ever leave, so a dome is the wrong form for the space available.
- [x] ~~The porte-cochère canopy is 40 x 24 m~~ (towers QA round 1: laps onto the curtain wall, four front columns) on four converging legs at r=14 —
      a 20 m cantilever. Deliberate-looking, but it is the next thing on this
      type that will not stand up.
- [x] ~~The two lift towers at the horns are blank cones~~ (towers QA round 1: fluted shafts, lift slots, windows, machine-room heads) with no openings and no
      top, and they read as cooling towers.
- [x] ~~The pool deck is a bare 130 m disc~~ (towers QA round 1: lagoon, loungers, lap pool, fountain, parterre) and the crescent sits at the back of
      it. It is the largest single surface in the type and carries one pool.

## Non-ground placement

- [x] `buildSkyE` and `buildSkyF` take `gy` (lift the whole tower), `noPlinth`
      (skip the ground plinth, apron and figures) and `hcut` (decay 1 cuts the
      body at that fraction of H instead of 0.8). `kput` adds all three
      components of `KOFF` and `bodyGroup` already routes instanced pieces
      through `useGroupXF`, so lifting both `KOFF` and the group moves merged
      meshes and instances together. `src/70b-perch.js` is the worked example:
      a fluted podium 90 m tall carrying a Skyscraper E with no plinth of its
      own, and a half-height ruined Skyscraper F on a lower shoulder.
- [ ] Only these two builders take the parameters. The other 31 still assume
      the ground, and several call `skyPlinth`/`apron` unconditionally.
- [ ] **`noPlinth` leaves the tower 10 m up.** `buildSkyF` drops the plinth but still starts the body at its `Y0` (10 m, the
      plinth's top), so a caller passing its roof's height as `gy` stands the tower 10 m clear of the roof. core/ruins found it on
      Stair's page in the Catch (2026-12-07: two of the Hill's three summit towers floating whole); the Hill now passes
      `SUMY - 10` (`src/89e-hill.js`). `src/70b-perch.js` passes `SH2` the same way and has not been measured: check its
      shoulder tower with `KRUINS.watch` before changing it.
- [x] (2026-12-07) **The stand-in figures' calls outlived them.** `9280ab8dd` (2026-12-06, "Remove kit proxies...") dropped `kdef('figB')` (and
      `figH`), but 28 fragments still `kput('figB', ...)`: `src/71b-forest.js`, `71c-ring.js`, `86b-darco.js`, `87-launch.js`,
      `89-arcbeam.js`, the arcoindian, trigon, crescent, ledge, sky-i/j, lighthouse, wing, drum, blades and quintagon builders, and
      the targets arcoindian3, arcpile, lozenge, parabola, podium, slice and strongbow. `kput` throws on an unknown name, so each of
      those builders stops at its first figure (the intact Hill did, on its summit, before 2026-12-07). Fixed in `src/89e-hill.js`
      only (its `person` keeps its four draws and draws nothing); the rest want the same, or a `kput` that skips the two names.
      Done the second way: `kput` in `src/30-kit.js` (and its nine vendored copies) returns on `figB`/`figH` before anything
      else (claude/merge-1205 `9691a2eb8`), so every caller keeps its `rng()` draws and draws nothing.
- [x] (2026-12-07) **The Hill's summit crown was upside down.** The paving rose 3 m to the RIM, not the axis, so the rim parapet
      and the head of the grand stair were buried in it, and the plaza planting (written for a crown at the axis) stood up to 3 m
      over the paving near the middle. `hillPaveY(r)` (`src/89e-hill.js`) is now the one paving height: level with the rim, 0.8 m
      up at the axis; the planting and Stair's page (core/ruins' ground) read it.
- [x] (2026-12-07) **The Hill has rooms** (`targets/hill/ROOMS.md`): Stair's floorplan behind the dwelling fronts, 3,589 rooms
      on 110 levels, with fates, an access graph, hazards, grades and caches, drawn at both decays. The rooms draw the facade
      (a glazed front to each, behind an open gallery); the kit's one-storey dwelling front, its painted panes and its dark
      backdrop are gone, its lip vines are not drawn and its terrace scrub stands upright (its rng() draws kept).
- [ ] **The shared builders' decay leaves dead windows in the air.** Ruined (decay 1), the Hill's summit roof city (the
      apartments row, the government building, the Wheel and the offices row: `buildApartments`, `buildGovernment`,
      `buildCultural`, `buildOffices`) has 56 pieces with nothing under them, core/ruins on Stair's page (2026-12-07): `winSmD`
      cards and their `~c` crack decals 44 m up, `paneD` 10-11 m up in the Wheel, `strip` and `slab` pieces 35-51 m up, three
      plain parts 14-69 m up. Decay takes a wall and keeps the windows and trim set in it. No page of this kit watches those
      builders ruined (only the targets' own sites are watched), so every page that draws them at decay 1 or more likely has
      the same. Stair's page watches the Hill outside `RSUM - 30` until a ruins pass on the builders drops a window with its
      wall (`biomes/catch/stations/oasis/80d-host-hill.js`).

## The Project (skyscraper A, decay 4) and the night state

- [x] ~~There is no variant of a tower a later people reoccupied WHOLE.~~
      `skyA` decay 4, sited by `ROWS.skyA.j` and gated by `ROWS.skyA.ds`, so no
      other builder is ever called with 4. Level 3's reduced hole density, the
      same shared `repairPass`, full height with its crown strut ring, and no
      cyan anywhere on it. 146 010 triangles of a 400 000 ceiling.
- [x] ~~There is no day/night or scene-state toggle in this kit.~~ A VIEWS
      preset may now carry a **seventh element**; truthy means night.
      `setView` is the only route into a view that anything uses, so the select,
      the button list `verify.py` clicks and `--all-views` all get it free, with
      no second control to keep in sync. `n` toggles by hand. Night is four
      light changes, one sky uniform, the fog colour and three `.visible`
      flags — nothing is rebuilt, because the fire is baked geometry on unlit
      materials in its own InstancedMeshes (`FIREKIT`).
- [x] ~~A 50% scatter of lit windows reads as dither.~~ `fireTerritories` /
      `fireBurns` in `src/69-mat-salvage.js`: twenty seeded rectangles over
      (bay, storey), frayed at their edges by an fbm. Counted rather than
      asserted — `window._projectFire` reports **1 111 of 2 284 cells, 49%**,
      which `verify.py` prints in its counters line.
- [x] ~~**The fire does not light anything.**~~ Towers QA round 2: three PointLights per Project at
      k-means centroids of its own fires (`fireLights`, 69-mat-salvage.js), visible only at night, flickering. It is emissive cards and additive
      spill; there is no point light, so the fabric around a window is lit by
      the night hemisphere and not by the fire in it. One `PointLight` per
      territory would fix it and would cost a shader recompile for the whole
      scene, which is why it was not done. Same root cause as the kit-wide
      "lit windows cannot out-shine a sunlit wall" complaint, from the other end.
- [x] ~~**The fires do not flicker and never will without an animation hook.**~~
      Towers QA round 2: `TICKS`/`tick()` (10-core.js, same hunk as the lighthouse patch) drives one
      uniform; `MAT.flame`/`MAT.ember` pulse per instance, phase from position.
- [x] ~~Projects D and H had builder code but no rows or presets.~~ Rows at
      `j=-1150` with `ds:[0,1,2,3,4]`; presets `Project D`/`Project H`, each with
      `at night` and `close`. Fire coverage (`window._projectFire`): A 1 111 of
      2 284 cells (49%), D 430 of 727 (59%), H 376 of 560 (67%). D and H burn
      hotter than the 50% the brief asked for.
- [x] ~~The Project's plinth can only come in to 110~~ Towers QA round 2: struts' feet 98 -> 80, podium 92. The Project's plinth can only come in to 110 because the 24 splayed
      struts land at r=98 (see below). It is still the loosest podium of the
      eight.
      Restand (A-H): feet 60, podium 70 — the struts stand nearly plumb under
      the shaft's rim (52.8), and the crown (strut ring ~95) is now wider than
      the podium.

## Plinths — the skyscraper podium pass

Measured from what actually stands on each podium, then rendered to confirm the
column ring, the cornice ring, the apron and the moss/rubble/tree rings moved
with it. Everything inside `skyPlinth` derives from `R`, so all of that follows
one number; the risk was per-builder decor written OUTSIDE it, and there was
exactly one instance (see the Skyscraper G item).

| | was | now | what sets the floor |
|---|---|---|---|
| A | 120 | 110 -> 92 (round 2) -> **70** (restand) | 24 struts land at r=98 -> 80 -> 60, 6 degrees off plumb under the rim |
| B | 110 | 82 -> 66 -> **54** | twelve legs at r=70 -> 56 -> 42, now raked fluted columns straight to the lobe tips |
| C | 115 | 96 -> 80 -> **66** | three hyperboloid legs at r=62 -> 50 -> 38 (7 degrees), feet sunk |
| D | 110 | 48 -> **44** | nothing but the shell: 34 at the superellipse corners |
| E | 105 | 48 -> **44** | the lens is 68 across, its edge fins add 3 |
| F | 105 | 48 -> **44** | lowest tray 34.8; widest tray 38.4 is mid-height (registered 56 -> 50) |
| G | 130 | 130 -> 116 -> **90** | stack and drum recentred, bridges 14 m, stilts under the quarter points; the drum's rim (80) |
| H | 110 | 56 -> **52** | keep 43.5 at the corners; the lowest ledge is 66 m up |

Restand (A-H, 2026-10-01; numbers and shots in `qa/towers.md`): registered radii
A 110 -> 100, B 100 -> 80, C 130 -> 90, D 120 -> 60, E 120 -> 60, F 56 -> 50,
G 150 -> 115, H 120 -> 65.

- [x] ~~**Skyscraper G's top tier floated.**~~ Restand: the upper blocks sat
      10 m (`gap`) over the lower ones with nothing between, intact or ruined;
      the ruin's one surviving upper block hung in the air (found by the stumps
      agent). Each upper block stands on four stilts on the block below; the
      upper glass core goes with the ruin's fallen blocks; the ruin keeps the
      bridge that lands on its surviving block (it kept the other one).
- [x] ~~**Toppled A's crown struts stood 30 m into the ground.**~~ Restand: the
      5 degree tilt is right (the body lies on its base, r 45, and its crown,
      r 70, bridging its 40 m waist), but the crown's strut ring stuck 25 m out
      all round. The struts on the underside are sheared to stubs.

- [x] ~~**Skyscraper G's podium bar floated.**~~ 240 m long at z=90, so its ends
      were at r=150 — 20 m outside a 130 m podium — with its underside at y=5,
      the podium's top. Both ends hung five metres clear of the apron. This is
      exactly the hardcoded per-builder podium decor that does NOT follow `R`.
      It starts at the ground now and rises through the podium.
- [x] ~~**Skyscraper G cannot shrink.**~~ Towers QA round 2: stack (x 70 -> 50) and drum (-70 -> -52) moved
      toward each other, bridges 67 -> 29 m, podium 130 -> 116. Its block stack's outer stilts stand at
      (115, 30) and the block corners reach r=127.6, so `skyPlinth`'s column
      ring at `R*.93` is already grazing them at R=130. Coming in means moving
      the stack, which is the building.
- [x] ~~**A, B and C are limited by their own legs, not by their podiums.**~~ Towers QA round 2:
      A struts 98 -> 80 (podium 110 -> 92), B legs 70 -> 56 (82 -> 66), C legs 62 -> 50 (96 -> 80). If
      the splay were allowed to come in — A's struts from 98, B's legs from 70,
      C's from 62 — those three podiums could halve like the other five did.
      That is a change to the buildings' stance and was not taken unasked.
- [x] `figures()` at the foot of each tower is now placed at `-PR, PR*1.28`
      rather than at a hardcoded `-100, 130`, so the crowd follows the podium.
      Nothing else in the eight builders referenced a plinth radius.

## Budgets

Budgets are a target, not a gate (this is a showcase). `verify.py` reports an
exceeded ceiling as `OVER`; `--strict-budget` makes it fail.

- [x] ~~**Scene triangles over 6M again: 6 242 534.**~~ **5 346 054** — under the
      ceiling with 654 000 to spare, and nothing was deleted to get there. The
      Perch, the Flatiron and every other type are all still in the showcase;
      the saving is entirely the shared-geometry pass (leaf card, `moss` at
      detail 0, the plain `postW`). The showcase had been over budget because
      its foliage cost eighty triangles a blob, not because it had too much in
      it.
- [x] ~~Scene triangles over 6M.~~ 6 015 160 → **5 757 024**, under the ceiling.
      Theodiga moving to its own target accounts for most of it; the rest is
      dead geometry removed from Skyscraper F (see NOTES).
- [x] ~~Draw calls over 900.~~ Worst view **1129 → 615** (`Robotics factory`)
      across rounds 2–3, against a 900 ceiling; opening view 770 → 507. Every
      view measured is under. Got there by merging per-storey geometry in
      Skyscraper B/F, Apartments, Hotel, Lab, Skyscraper D and both Offices.
- [ ] **Further draw-call headroom, if it is ever wanted.** The builders that
      still emit the most meshes are `fac` (109) and `skyD/0` (30);
      `verify.py --assert` prints the per-type mesh counts, which is the list to
      work down. Note the ~50 kit InstancedMeshes are `frustumCulled = false`
      and always draw, so about 50 calls are a floor merging cannot reach.

## Dalab (`--target dalab`)

- [ ] **The great dome's size is a guess.** "Wider and taller than the Voth
      palace" needs that project's dimensions; built at DR=110 / DH=95 and
      rescalable by those two constants alone.
- [ ] Room fit-out inside the section is legible but small — beds and benches
      read as blocks at any distance. Wants a closer preset or larger fittings.
- [ ] Only the domes exist. Mounds, settlements, streets, embassies, the Halls
      of Reformation and the life layer are all still to do.

## Theodiga (`--target theodiga`): the Dome on the Water (2026-11-11)

- [ ] **No way up to the deck on `--target theodiga`.** The deck stands on the crest blocks' roofs (H+20); the hall on it has
      no doors, and the crest's light-well and tunnel slots under the dome's chord are covered by the deck. On
      `theodiga-today` (T-dome-1, 2026-11-16) the pilgrims come up from the middle kora by the two Pilgrims' Stairs. Each is
      a shaft in the faith's ashlar under the deck's chord, with five flights in two lanes up through a well cut in the deck
      into the sheet's stair heads (`settlements/theodiga/src/44-th-dome-today.js`, `8ay4-th-dome-today.js`). On that page
      the frame is also re-glazed with salvaged panes, a tint a pane, except at the Tear; the Hall of the Song likewise.
      The ruin page is unchanged. The clergy's stair is the Priests' House's interior.
- [ ] **The tear faces west and upstream.** In the ruin the empty frames show the kit's dark void (as the old public
      dome's did) and the torn sector is open through it; from the east and from downstream the dome looks whole (the
      'Dome ruin' view looks from the west). The fallen ribs are the kit's rusted posts (`postR`), not curved rib pieces.
- [ ] **Piers show through the water.** `MAT.water` is translucent, so the piers' submerged length reads under the
      intact reservoir; there is no bed under it to stand them on (they go to y = 0).
- [ ] **Not in the kit target.** `buildDam` is placed only on its own page; the kit showcase never places the dam, so the
      dome exists only where `targets/theodiga` is on the page. A world that places Theodiga needs both fragments.
- [x] ~~The river does not pass the ruin~~ (the owner, 2026-11-15: "there should still be a river/cascade passing through the
      broken dam"). The ruin's lake now stands at the Notch's sill (273 m) and spills through it down the face, a sheet of white
      water widening to the canyon floor, with spray at its foot; the river runs down the canyon in a channel cut into the mud,
      and the silt keeps a way open to the Notch. The light tunnels under the cascade are not drawn (the face stays whole).
- [x] ~~The cascade does not move.~~ Theodiga's water is on core/water (2026-11-15, `targets/theodiga/77c`, `90w`): the lake
      and the plunge pool still water, the overflow and the river flows, the cascade a fall that follows the battered face
      (`WATER.fall`'s `face`), the intact outlets falls; all moving on core/atmos's clock. The kit's own water meshes in
      `buildDam` are drawn only on a page without those fragments.
- [ ] **No spray cloud at the cascade's foot.** `drawFall`'s spray comes from core/atmos's particles, which this page does not
      take (only the four core/atmos files the water needs). The river is a flow at 1 m over the scene's ground plane at 0.
- [ ] **The kit's own camera, probe and inspector, not core/host.** Every Ancients page shares them (`90-scene`, `91-probe`,
      `92-camera`); moving the kit onto core/host is a kit-wide port, not Theodiga's.

## Theodiga today (`--target theodiga-today`): the town on the east rim (2026-11-16)

The ruin of `--target theodiga` (its fragments read in place) with the town of `settlements/theodiga` (`PLAN.md`): core/city's
records drawn from the scrap Xanadu set and the Qiblai kit (`XAK`, `kit_bundle.bundle(scrap=True, qiblai=True)`).

- [ ] **The town's drawer is a second copy of Strongbow's** (`settlements/theodiga/src/8ay1-th-town.js`, after
      `settlements/strongbow/src/8ax1-sb-town.js` on `claude/keen-swanson-68a311`): protos from `XAK`, `isleFlatten`, the three
      layers by distance, the cells. Both should draw through one core/city host module (an `XAK` town drawer), written when
      Strongbow's branch lands; the bundles (`th_city`, `th_xak`) likewise duplicate `sb_city`, `sb_xak`.
- [x] ~~No Stair of Descent, no roads down~~ (T-town-3, 2026-11-16): the Stair of Descent (a stair-block on the crest's east end,
      five flights in two lanes, 40 m), the Salvage Road (nine legs, 2.9 km at 15 %, to the canyon floor) and the Silt Road (four
      legs, 1.6 km at 10 %, to the silt flats) hang on the east wall as drawn (`settlements/theodiga/src/41-th-descent.js`,
      `8ay2-th-descent.js`; `buildDam` hands over the wall on its grid).
- [x] ~~The ways are plain masonry; nothing at the roads' feet~~ (T-town-4, 2026-11-16): the ways are the library's dressed ashlar
      (Qiblai's pack, world-scale uvs); the salvage yards (13 scrap buildings, 11 KRUBBLE heaps of the Dome's white panels, a
      456 m track) stand on the canyon floor at the Salvage Road's foot, 39 field strips and 3 huts on the silt at the Silt
      Road's (`settlements/theodiga/src/42-th-works.js`, `8ay3-th-works.js`).
- [x] ~~Nobody on the ways or in the works; no crane or carts; no channels~~ (T-life-1 and T-works-2, 2026-11-16). The
      people out are townsfolk on the streets (about one for every 25 of the census), pilgrims on Gate Square, the ways, the
      middle kora and the Dome's deck, salvagers, farmers, and the Devisers and their haulers at the bore
      (`settlements/theodiga/src/45-th-life.js`, `8ay5-th-life.js`). Lamps line the streets, the square, the kora and the
      bore, glowing at night, with six lights and the town's windows lit after dark. The yards have two derricks over the
      biggest heaps and handcarts on the track. The silt fields have channels between their columns of strips. All of it is
      the town's own instances (core/ruins skips the town by name).
- [ ] **The figures are the kit's cylinder people** (body and head), posed but not animated; the census is not on
      core/simulation. The Warden's House is a scrap court, not its own building.
- [x] ~~Black walls and windowless houses at a distance~~ (the owner, 2026-11-16): the town's drawer took Strongbow's three layers,
      so a scrap house's wall panels and a Qiblai house's window surrounds dropped out past 300 m and the glazing past 200 m,
      showing dark bodies and black holes. Now two layers: every big piece and every plain box of 0.7 m or more at all
      distances (3.6M triangles, simplified far off by core/lod), the small detail within 300 m (2.5M). The view from Gate
      Square draws 5.0M triangles (it drew 3.2M). The crest's cultural dome over the Notch (x -170) is gone in the ruin.
- [x] ~~The arcology has no insides~~ (T-arc-1, 2026-11-16, the owner: "bring in theodiga arcology interiors"): its inhabited
      levels (the Dome's deck, the crest's blocks, the gallery in the dam, the six standing fin heads; 70 units from the
      blueprint's sheets, 283 storeys, 2,721 rooms) are on the kit's interiors pass and cut-away (`theodiga-today` is an
      interiors target): white partitions with doors on core/door, 14,753 pieces of Xanadu furniture from 117 audited room
      templates, drawn when a part is opened. Ten parts open apart (the select "Interior", `[` `]` a level, `x` closes);
      views 'Inside the crest', 'Inside a fin head', 'Inside the Dome'.
- [x] ~~The Dome's deck rooms are unwalled areas~~ (2026-11-16, the owner: "Yes, the Dome next"): every room on the deck but
      the three open ones (the Hall of the Song under the old fluted dome, the Threshold of the Fall, the Damsel's canopy) is a
      pavilion, walled round with its door on the crest's side (`TH_ARC.OPEN`); the big halls are laid out by
      kits/ancients-interiors' hall recipes in a Xanadu dress (`TH_ARC.RECIPE`, `TH_ARC.DRESS` over the Ancients' as
      `AI.DRESS.xanadu`): the Relic Hall, the Lamp Hall and the Choir as galleries, the Offering Hall as a reception, the
      Treasury and the Vestry as store halls. 417 pieces on the deck (it had 177); the recipe audit passes.
- [ ] **The Xanadu dress borrows the Ancients' couches and low tables** (a reception's recipe needs two divans and the bundle
      carries no Xanadu divan); its pallets are strongboxes, its rugs, sacks and hangings left out. A Xanadu divan, rug and
      hanging in the catalog would finish it.
- [ ] **The interiors stand inside solid shells**: the crest's blocks and the fins are the kit's solid boxes, so the rooms show
      only through the cut-away; their windows are painted on the shell, not cut through to the rooms. The gallery's rooms sit
      inside the dam's mass with no openings to the faces. On `theodiga-today` the crest's face-side windows are the kept
      (glazed) ones, not the ruin's dead ones.
- [ ] **The bore to Stair is drawn 90 m deep** (T-town-6, 2026-11-16; `settlements/theodiga` PLAN.md "The bore to Stair"). Its
      mouth is a hole of two grid cells by two in the east wall, which only the headwall hides; a view from inside the rock
      would see the void behind the face. The bore past its drawn depth, the licence gate's booth, and the people (Devisers,
      haulers) are owed. The gate stands at the drawn stretch's end (72 m), not a few hundred metres in.
- [ ] **The dam's interiors ride on two wrappers** (`settlements/theodiga/src/8zz1-th-arc-host.js`): `AI.kitPlan` takes the dam's
      plan whole and furnished though its row is the ruin, and the one site is split into ten parts after the pass. Both would
      be cleaner as options of kits/ancients-interiors (a per-type ruin fraction) and of the pass (a plan's own sites).
- [x] ~~The town has no interiors~~ (T-town-7, 2026-11-16, the owner: "Town interiors"). Every scrap building the town
      places takes its rooms from the Scrap Xanadu set (`kits/interiors/sets/xanadu-scrap.js`, now in this page's bundle:
      build.py `INTERIOR_SETS_TARGET`). Each kind is planned and furnished once and turned onto every plot
      (`settlements/theodiga/src/46-th-town-rooms.js`). Each quarter is a site of the kit's cut-away beside the arcology's
      parts (`8zz2-th-town-rooms.js`). The furniture is records at load. The rooms' partitions, wall linings, floors and
      furniture are drawn when a quarter is opened, one quarter at a time.
- [ ] **The Qiblai buildings, the Cistern Pavilion and the Granary have no rooms.** The scrap set skips the two defs; Qiblai's
      rooms (`kits/qiblai` 89q5) are drawn by its own builders and are not wired here.
- [x] ~~The census does not walk~~ (T-sim-1 and T-sim-2, 2026-11-16). The census is on core/simulation
      (`settlements/theodiga/src/47-th-sim.js`): a settlement of 611 places and 5,016 residents dealt to homes and posts.
      It walks a graph built from the drawn geometry (`48-th-walk.js`), about 11,700 nodes:
      - the streets, the square and the three ways down the wall;
      - the yards and the bore's spur, and the fields;
      - the kora, the Pilgrims' Stairs and the Dome's deck;
      - every storey of the arcology.

      Every place's door is on the graph, and no place is unreachable. The page steps the sim a world minute at a time on a
      72-minute day starting at 07:00, and draws `SIM.pose` for everyone out of doors (`8ay9-th-walkers.js`). The static
      figures stand down.
- [ ] **The walkers are the kit's cylinder figures**, unanimated, with no walk cycle and no activity poses. An indoor
      resident is hidden, not drawn in the opened rooms. The arcology's storeys are a node at each unit's middle, not its
      rooms, and its fin heads reach the kora by a straight "bridge" edge. Posing 5,016 residents costs about 5 ms a frame.
- [ ] **Theodiga's economy and money** (T-econ-1 to T-econ-3, T-money-1, 2026-11-16, `settlements/theodiga/src/49-th-econ.js`,
      `49m-th-money.js`). What runs:
      - The makers make, the carters haul, the households and messes eat, and the books balance.
      - The iron tools, the Lamp Hall's butter and the robes wear and are bought again.
      - The caravans by the East Gate road bring tea, charcoal and garments and take the scrap and iron over; the
        Devisers' rarities leave with them.
      - Wages and prices are paid in quds.

      What is off:
      - **The Dome's fall lasts about fifteen months on the page**, a year at the yards' scheduled hours (the owner
        asked for "about a year"; T-town-9). The walk down the face costs about a fifth of their day.
      - The yards' rate (0.25 lots a worker-hour) and the makers' surplus (1.9) are set by nine days on the page. They will
        drift as the town changes; rerun the page's week after an economy change.
      - The yards' cookhouse serves the foods the warehouses hold most of (core's `economyMeal`), not the diet, so it
        leans on the grain: about 1.2 to 1.4 days on the page. Honey is made at about 0.8 of its use, from 7.6 days down
        to about 4.8 over nine days.
      - The poor tier's labourers who work the yards still walk home to eat.
      - The kitchens, churns and smelter are staffed by the census, not by their output, so their goods carry idle hours
        in their price: bread 15 quds against grain's 5, iron 1,088.
      - The caravans pay nothing yet, and the rarities' sale earns nothing (M3).
      - The yields are sized to the census (TH_ECON's diet and a surplus of 1.5, raised from 1.25 when a week on the
        page ran grain down), not to the fields' areas.
      - The robes wear and are bought, but are not drawn by their wear.
      - The Devisers' mules (no port) are not drawn.
      - The turn of an hour still costs a step up to about 0.2 s, from errand routes the warm-up does not cover.
- [ ] **The Panel Row's kitchens cannot take a hearth** (`kits/interiors/sets/xanadu-scrap.js`, `xa_scrap_row` houses: a room
      2.2 m wide with the stair in it; no hearth fits at any seed from any culture). The town furnishes them as stores
      (`8zz2-th-town-rooms.js`, `AIK.townRekinded`). The set should widen the kitchen or move the stair.
- [ ] **The east plateau is the town's ground only on this page.** With the town on the page (`THCITY`) the ruin's east plateau
      is drawn on `THCITY.town.ground` out to x 1260; on `--target theodiga` it is as it was (rough, to x 770).

## Veladiga (`--target veladiga`)

- [x] ~~Piers read flatter than the sheets.~~ They are now swept from a five-point
      X section whose half-width follows the bay opening and whose projection
      peaks at the springing, so they splay toward the foot as the sheets draw.
- [x] ~~The city-centre wheel reads as a cluster of blocks.~~ Removed from
      Veladiga at the user's direction and rebuilt at its own scale as the
      Cultural centre in the kit and repaired targets (`src/67-cultural.js`).
- [x] ~~The park downstream is a flat plane.~~ Seven terraces and a tailrace
      channel, both driven off one parameterisation of z (see NOTES round 10).
- [x] ~~The span did not contain the water.~~ 129-219 m of open canyon at each
      abutment; arc radius 760 to 1000 at A=1.0 rad closes it against rock at
      759-841 m.
- [x] ~~Floating polygons at the crest.~~ The highway band sat 16 m above the
      deck and the promenade blocks stood 34 m clear of the downstream face. The
      deck is now a real corbelled cantilever out to ~96 m and carries both.
- [x] ~~The floor plates spanned the breach as full-width shelves.~~ Each level
      now keeps only a ragged, drooping stub off each edge, sized in metres
      (2.5-16 m) rather than as a fraction of the tear width, with whole levels
      missing where the plate went clean.
- [x] ~~The breach tear is driven by `fbm` on a fixed axis, so the rip widens with
      height but does not undercut.~~ `scal(y)` adds two lobes of width below
      the crest and none at it, so the crest overhangs the notch; the plate
      stubs follow it (qa/arcB.md).
- [x] ~~The scour plume downstream is a Gaussian widening with distance.~~
      Braided channels with bars, a distal fan, terrace steps planed off in the
      channel, scour scaled into the park's height (qa/arcB.md). Water threads lie in
      the braid troughs, because without them the braids read as flat sand.

## Hexahedron (`--target hexahedron`)

- [x] ~~The two pyramids are turned 60 deg, not 120.~~ Superseded: the two
      plans now share a base vertex with each base lying along the other's leg,
      verified numerically (collinear to a dot product of 1.000000, closest
      distinct tips 482 m apart).
- [x] ~~The apex is a sharp point.~~ It is a ridge, with the cultural centre
      running along it as elevation 3 draws.
- [x] ~~The upper apex cantilevers past the ground works with nothing under it.~~
      Not a defect: the supports cluster on the computed centre of mass, and
      in-world the structure is reinforced with long-lost carbon nanomaterials,
      so the imbalance is intended and held.
- [x] ~~Both pyramids were open shells.~~ Great soffit under the upper city,
      deck over the lower city, floor to the lower truncation, and the summit
      closes to a point. Both new faces are dressed rather than left blank.
- [x] ~~`RUINS` greens the ground under `+r.s` in every target except hexahedron.~~
      Mostly a misdiagnosis: `+s` IS the ruin wherever DECAYS has 1. Wrong only
      where DECAYS omits 1: hexahedron and veladiga, both fixed (qa/arcB.md).
- [x] ~~Windows were inserted into the balconies.~~ They sit on the terrace wall
      below each tread now, three storeys to a 20 m riser.
- [x] ~~The terrace cells are still boxes on a ring.~~ Round 3 (qa/arcB.md):
      the front row of every upper tier and the outer row of every hung lower
      tier are built storey by storey from five instanced modules -- loggia
      (fins, soffit, recessed glazing, planter lip), punched window with
      reveals and hood, Soleri apse vault, oversailing eave, planter -- in four
      hashed types (loggias, terraced setbacks, apse-topped, closed). The rows
      behind are roof-garden blocks with a glazed band. Lit glazing at night.
      Depth reads through vertex colour (nothing casts shadows). Still open:
      the lower city's inner row is plain boxes; cells are sparse along a tread
      (one front cell per ~26 m), which is the old layout's spacing.
- [x] ~~No interiors behind the promenade bands, and the cultural centre at the
      summit is a single block.~~ The riser behind each promenade is an arcade;
      the summit is a ribbed parabolic vault hall (qa/arcB.md).
- [x] ~~The imported hypertree is one species (Ironbark) and one specimen.~~
      Round 3: a grove of all four (Ironbark, Ghostwood, Prism gum, Gate
      baobab) at Mav's Refuge's sizes, habits from biomes/hyperjungle's
      SPECIES/LOWER data, the biome's bark textures and leaf cards on kit
      instancing, ghostwood racemes and baobab pods. Charged to mav/0, not
      biome/0. The Ironbark's draws are unchanged. Crowns are still grown,
      not ported (no structural branches).
- [x] ~~Shafts did not reach the soffit.~~ They run to the waist inside the
      closed lower shell, so the connection cannot depend on a continuous
      inverse agreeing with a stepped surface. Capitals and footings added.
- [x] ~~The collapsed flank does not sag.~~ Round 3: at d=2 everything held up
      (merged shells, and kit items placed before the shafts) droops on the
      failed side, zero over the surviving shafts, rising with distance from
      the centre of mass to 34 m at the rim. The spine still holds: a droop,
      not a fall. Subtle at hero range; reads as the lower point dipping.
- [x] ~~Camera presets hard-code targets.~~ The builder exports `HEX_SITE[d]`
      and the views read it (qa/arcB.md).

## The Span (`--target canyon`)

- [x] ~~The three fallen payloads ... could use heavier debris fields.~~ Each
      throws a debris field downrange (skin plates, fittings, 150 rubble).
      Interiors unchanged: more holes dissolve the shells (qa/arcB.md).
- [x] ~~Payload sway in the rusted variant is a fixed tilt.~~ Derived from the
      cables now; on the rusted prison one cable has parted (qa/arcB.md).

## Rehabilitated (decay 3, folded into `--target kit`)

- [x] ~~**Folding decay 3 into the kit does not fit.**~~ Folded on 2026-09-28
      by the user's choice to accept the overage: `DECAYS=[0,1,2,3]` in
      `targets/kit/89z-rows.js`, and the `repaired` target is retired. Measured
      with the fold, the stump fix below and Projects D and H: **8 362 742**
      scene triangles against the 6 000 000 ceiling (110 type/decay pairs, 185
      registered volumes, 152 795 instances); `--assert` reports it as OVER,
      which is expected. Every other invariant passes; worst draw calls
      measured so far 886 of 900 (Rehabilitated D).
- [x] ~~**Every type at decay 3 is a STUMP.**~~ The standing test is `d!==2` in
      `bodyGroup` and in Skyscrapers A, B, C and G, so only a toppled tower is
      cut. A rehabilitated tower now stands at full height, dressed by the same
      `repairPass`.
- [x] ~~**The row presets had to be pulled in.**~~ FIXED (shared-code round, 2026-10-01): the kit rows are laid out from measured footprints (`ROW_FP`) and preset depths (`ROW_V`) in `targets/kit/89z-rows.js`; `s` widened where three sites did not fit (the Gate 800 -> 920, the factory 330 -> 640, ...), and every row's z gap clears its own presets, so the `ROWV` cap no longer binds. Widened rows are framed by scaling the preset by s/s0. The kit runs to z ~58 500 (was ~45 000). With a building at x=0 in every
      row, a row shot deeper than the row spacing stood inside the next row's
      rehabilitated building. `ROWV` now caps the distance 90 m short of the
      next row, so nine row shots (skyscrapers A, B, D, E, G, H, Megastructure,
      Starport, Lab) are tighter than they were designed. They frame the
      intact, rehabilitated and ruined sites; the toppled one sits off frame.
- [ ] The repaired pass dresses **every** type identically. (Partly: the Starport has tents, and the
      towers A, B, C, D, G, H get a hoist gantry, cable, load, winch house and scaffold cages, `skyHoist`.) A police station and
      a cathedral-scale laboratory get the same vocabulary of lean-tos and water
      butts; some types would read better with their own accretion (a factory
      wants scrap yards, a starport wants tents on the aprons).
      *Partly done:* the Foundry builds its own scrap yard at d=3 (domestic QA
      round 1) and the Starport its tents (civic QA). The shared pass is unchanged.
- [ ] Patches sample the wall faces, not the actual holes, so a patch can land
      on intact fabric. Reads fine — people board over cracks too — but a true
      hole-aware patch would need `holeFn` to record where it punched.

## The Hanging City, the lattice pyramid (`--target spire`; was Vashtir)

Round 3: Vashtir, the recursive spire, was REPLACED by a Shimizu Mega-City
Pyramid type arcology (same file, builder, type key and target; git keeps the
old code). Its four entries are closed by the replacement:

- [x] ~~Vashtir: open child bases; proportion; radial symmetry overhead; torn
      parasol fans floating~~ — the form they described is gone.
- [x] ~~Vashtir: intact contrast low, white on white~~ — the new frame is white
      tubes on darker steel nodes, sleeves and bands, read against the sky
      through the lattice; the hung towers are blue glass.

Open on the new build (see `targets/spire/NOTES.md`):

- [ ] Debris does not rest on anything but water: a fallen member or tower that
      would land on a podium block is moved, not laid across it.
- [ ] No interiors in the decks and podium blocks: a ruined tower shows a dark
      core and floor plates through its holes, nothing more.
- [ ] Not in the `kit` target (it never was); it has only its own target.

## From the brief (the detail pass, not yet started)

- [x] ~~Materials are first-pass canvases.~~ Done in round 4: panel seams and
      fasteners with per-sheet roughness breakup, rust keyed to the bottom of
      each tile (= under every ledge), verdigris split into its own copper
      material, board-formed concrete with tie holes and damp stains, brick in
      common bond, and a fresnel rim on the glass. See NOTES.md for the three
      traps (sRGB on data maps, metalness with no envMap, clone() dropping
      onBeforeCompile).
- [x] ~~*Civic, round 2: hood-and-sill mouldings on the Government's arched windows (`civHoodGeo`) and a flared cornice on each tier. No general `moulding()` helper yet.*~~ The helper exists (shared-code round): `moulding(profile, path, opt)` and the stock sections `MOULD.round/band/sill/hood/cornice` in `38-helpers2.js`. The Government's hoods, sills and cornices, `domMould` (now a wrapper, bit-identical), the Hotel's court sills and hoods (now curved, merged) and the Cultural centre's bands all use it. Still open below: the Gaudí bone-work vocabulary itself (finials, bulb tops, buttresses).
      No Gaudí bone-work yet: window mouldings, finials, bulb tops, bone-rib
      buttresses, and the `moulding(profile, path)` sweep helper they need.
      *Started (domestic QA round 2):* `domMould(pathFn, wallNormal, r, knots)`
      in `64-houses-def.js` sweeps a knuckled bone roll along a path and returns
      a geometry to merge (no draw call). Used on the Foundry's end-wall arches,
      the Amphitheater's vomitoria and House D's apse edge.
- [ ] Interiors are floor slabs only — DONE for civic (`civRooms`; round 2 added the Hospital podium's ward bays) and towers (`skyRooms`, in the
      bays that are actually open). Interiors are floor slabs only — no corridor light strips, touchpad
      panels, conduit bundles or machinery silhouettes behind the openings.
      *Done for the civic builders (`civRooms`) and for the domestic ones whose
      shells are eaten through (`domRoom`): Laboratory storeys, Apartments A
      trays, Houses A and C.*
- [x] ~~Decay is uniform rings.~~ Round 5: `rubbleRing` now banks rubble against
      the wall it fell from (same signature, so all 33 types improved at once);
      `upFaces`/`ledgePoints` sample a structure's own flat surfaces so moss
      lands only where something faces the sky and vines and water-staining come
      off real ledges. Applied to the Laboratory, Hotel and Apartments A.
- [ ] **Glass shards in ruined window openings** — DONE for the civic group (`civWin`) and the towers
      group (`skyShardMark`/`skyShards` in 52-sky-abc.js: A-D, G, H, Hotel, Cultural, Flatiron, K).
      Still open for the other groups. The one decay sub-item still
      outstanding. Unlike the rest it cannot be done in a shared helper: the
      windows are `kput` directly at ~15 call sites, so it needs either a
      `deadWindow()` wrapper threaded through them or shards baked into the
      `winD`/`winBigD`/`winSmD` geometry itself.
      *Done for the civic group (`civWin`) and the domestic group: every dead
      kit window there goes through `civWin`, and the curtain walls and arched
      glazing that are meshes (Houses D, E, F, the Foundry's end walls) get
      `domShards`. Other groups' builders still `kput` bare.*
- [x] ~~No ground contact.~~ `terrainH(x,z)` exists (returns 0) and everything
      meeting the ground asks it. `apron()` lays a graded skirt; it is inside
      `skyPlinth`, so all eight skyscrapers have one, plus the Laboratory and
      Starport. **Remaining types still meet the ground on a hard line** — the
      call is one line each where it is wanted. *Civic types done (qa/civic.md):
      aprons on Offices A, Library, Government and the Gate's feet; the rest stand
      on berms, a hill, discs or plinths.*
- [ ] *Civic parts DONE (qa/civic.md): data-centre hatches and ducts, the Gate crest lattice, legged robot chassis (round 1); Campus wings bend (round 2). Open: Mega warts, Skyscraper B's crown (other groups).*
      Campus wings should bend (UFM); the data-centre fin row needs hatches and
      ducts; the Gate deck needs an organic lattice; Megastructure "Unnamed"
      wants irregular Beksiński warts (DONE, domestic QA round 1); the robot chassis are placeholders;
      Skyscraper B's crown is undersized.
- [x] ~~Theodiga wants light tunnels, an irregular fin mosaic and a rougher
      canyon.~~ All three done. The canyon now carries bedding planes, vertical
      gullies and a talus of fallen blocks; the fin cells cluster into patches
      and bands instead of scattering by coin-flip; and the light tunnels are
      punched clean through the downstream face with collars, open shafts and a
      recessed glow. `buildDam` was shared source in `src/77-dam.js` (since 2026-11-15 `targets/theodiga/77-dam.js`), so this
      lands in any future kit that places the dam again.
- [x] ~~Vegetation is lollipop trees.~~ `VEG.tree(x,y,z,species,h)` is the hand-off
      point, with a cheap default; `trees()` and every planting call go through
      it, so the flora pass is one assignment.
- [ ] `dist/ancients-lib.js` (builders + kit, no scene) does not exist yet, and
      the builders still take `(scene, gx, gz, d)` rather than the
      `(parent, {x,z,yaw,decay,seed,terrainH})` contract in the brief.
- [x] ~~**Darco is the only near-black type in the kit.**~~ Repalletted. The
      four skin/deck materials were near-black (`0x100e0c`), about a thirteenth
      of the kit's own concrete; they are now roughly half of it on the same
      warm grey (`0x625a52` intact, `0x786e64` ruined). Still the darkest type
      by a wide margin, still dark enough for the ember openings to read
      against, but the same stone as everything else. It also made the
      cellular skin far more legible at distance than the charcoal did.
      `MAT.darcoVoid` stays at `0x030405` — recesses should still be black.
- [x] ~~**The Forest Arcology's planted rings are hexagonal, not circular.**~~
      Resolved by splitting the type rather than changing it. The hexagonal one
      is now the **Forest Tower**; the circular-torus reading is the **Forest
      Ring**, its own type on a barrel. A hexagonal plan is correct for the
      Tower — the six columns ARE the hexagon's corners.
- [x] ~~Canopy blobs are coarse at eye height.~~ `lumpy()` displaces each
      crown and scrub geometry ONCE at kdef time by an fbm of its own vertex
      position, with the underside pulled in harder than the top. Two crowns
      and two scrubs, picked per plant. Costs nothing per instance (an
      Icosahedron is non-indexed, so coincident vertices displace together and
      the shell stays closed) and the forest stopped reading as a bag of
      marbles.
- [x] ~~**The Forest Tower is within 7 000 triangles of its 700 000 ceiling**~~ obsolete (leaf card): 76% after QA arcA.
      (693 652 ruined / 691 542 intact). The tower took ~95 000 and the budget
      for it came off the bole geometry (24 triangles to 10, open-ended: both
      caps were buried) and the plinth groves, which are 90% under the building
      where nobody can see them. There is no easy headroom left: the next
      addition to this type has to be paid for by a matching cut, and the
      obvious remaining candidate is `figH`, a 48-triangle sphere for a head.
- [x] ~~**The Forest Tower's shear reveals a flat back wall.**~~ FIXED (QA arcA): pale floors with dark soffits, stubs, cross walls, dead windows, hanging slabs. The dark
      `MAT.guts` lining and its floor plates give the bite depth and a proper
      cross-section read, but the lining is one smooth surface — no cell walls,
      no partitions, no fallen slabs hanging. Compare the Veladiga breach,
      which has the same problem solved only slightly better.

## Forest Ring (`--target ring`)

Built by an agent over several rounds; transcribed here because it was told not
to edit this file. Verified independently at each round. Final: **660 058
intact / 672 852 ruined** of 700 000, worst **42** draw calls over 22 views, all
six invariants PASS, error panel clean, 32 registered volumes. `dist/forest.html`
re-verified byte-identical afterwards (693 652 tris, 47 180 instances), which
confirms this type's cheap-geometry helpers (`frArcGeo`, `frDoorGeo`) are local
and did not touch shared `arcShape` / `arcWindowGeo`.

- [ ] **The wheel hides the barrel's belly.** A 1440 m half-torus at the
      barrel's own mid-height is wider than the 808 m hub, so from any normal
      three-quarter view the bulge is occluded and the barrel reads as a tapered
      drum. Only `'The barrel'`, from just above the deck, shows the full
      profile. Inherent to the instruction, not a defect — but the type's two
      ideas cannot both be seen at once from the ground.
- [ ] **The cutaway floors do not read as a building section.** Twelve plates at
      8 m centres exist in the crown's wedge and the fix history behind them is
      sound (the inner shell had to be punched by the same predicate; the plates
      had to be pale concrete, not void-black; each needed a dark soffit). But
      the crown is a SHALLOW STEPPED MASS — it steps up as it steps in — so
      there is never 96 m of solid material at any one radius to cut through,
      and what shows is three or four ledges in the slot wall, not a stack.
      A real section needs deep fabric, which this form does not have.
      I re-aimed `'The section'` myself: it looked 38 degrees DOWN into the
      wedge, which shows the slot's floor and rubble and none of its side faces.
      It now runs nearly level along the slot at mid-stack height.
- [x] ~~**Nothing connects.**~~ FIXED (QA arcA, `qa/arcA.md`): gates through the barrel at every bridge, gate squares, real stair flights with landings and rails. The four bridges land on the rim but there is no
      stair, ramp or gate down into the town's street, and the barrel-end
      landing is a balcony on a blank wall. The eight radial stairs in the crown
      have no landings or handrails. 236 houses on the rim are still effectively
      unreachable — the bridges made this better-looking, not solved.
- [x] ~~**The under-truss is decorative**~~ FIXED (QA arcA): roll-fixed `rbeam`, diagonals and lateral ties. — a sagging line of boxes with
      verticals; the deck would not stand on it. Spokes are single straight
      boxes whose roll `beam` leaves to `setFromUnitVectors`, so a
      near-horizontal strut's cross-section is arbitrarily oriented.
- [x] ~~**The half-torus has no interior**~~ FIXED (QA arcA): the ruin's cut face is a section of floors, soffits, lining and cross walls., and the ruin's cut face is a plain
      half-disc — the cutaway treatment given to the crown and shoulder stops at
      the wheel.
- [x] ~~**The wheel's wood is open woodland, not forest**~~ FIXED (QA arcA): 240 m2 a plant, lanes and four gate squares in the town. — 450 m² a plant against
      the crown's 170, because the annulus at crown density would be 200k
      triangles alone. The town is one building type in two even rows on one
      circular street: no squares, side lanes, or corner treatment.
- [ ] **A stepped crown cannot be seen into below 36 degrees of depression**, so
      the three-torus idea reads properly only from the air. The two inner
      toruses carry 24 m of planting against torus 0's 36.
- [x] ~~**The arches and doors are visibly faceted from directly underneath**~~ FIXED (QA arcA): 14 and 9 segments. — 8
      and 5 curve segments instead of 24 and 12. This bought 81k triangles to
      pay for the wheel (445 arches, ~680 doorways). Worth knowing the lever
      exists; worth knowing it shows.
- [x] ~~**ring/1 is at 96% of budget**~~ obsolete (leaf card): 76% after QA arcA. — ~27k of headroom. Anything further wants
      something taken out first.
- [x] ~~The ruined shell thins toward the foot~~ FIXED (shared-code round): `holeFn(d,seed,cut,scale,foot)` takes `{y,h,k}`; the Ring's ruined shell eats up to +.2 more below its waist (`rotF`, windows tested after their rng draws so nothing downstream moved). Was: `holeFn` has no height term
      without a `cut`. A `holeFn` limitation that will recur in any type eroding
      a tall shell. The breach is a single wedge that widens inward but never
      undercuts — as logged against Veladiga. Decay 2 unsupported.
- [x] ~~**Canopy coarse at eye level on BOTH forest types.**~~ Solved by the shared leaf card. `frCrown` and
      `foCrown` are each a displaced 80-triangle icosahedron. Raising the
      displacement frequency fixed the "green boulder" read, but at 10 m they
      are still faceted lumps. **This wants a different tree, not a different
      amplitude, and it should be fixed once in shared code rather than twice.**

### Worth keeping
`scratchpad/ringagent/jscheck.py` — compiles the built script with Chromium's
`new Function()`, which parses without executing. A real syntax check in ~3
seconds instead of a 7-minute verify round. This is the closest thing the kit
has to the `node --check` it cannot run, and the single most useful tool any
agent has added to this repo. It belongs in the repo proper, not a scratchpad.

## Arcbeam (`--target arcbeam`)

The canyon bridge-city. Transcribed from the builder's hand-back; it was told
not to edit this file. Verified independently: 644 102 intact / 646 314 ruined
of 700 000, worst 45 draw calls over 16 views, all six invariants PASS, error
panel clean, 31 registered volumes.

**Measured against the sheet rather than asserted:** raycast at mid-beam height
at three z stations gives a clear span of 939 / 961 / 974 m, mean 961, against
the sheet's 960. The first cut measured 874–908 because the canyon wall's relief
eats 25–45 m off each face — the nominal rock line is now set 33 m back so the
OPENING is 960, not the centreline spacing. Section 96 x 270 m = 1 : 2.81,
which satisfies "thinner than it is tall".

- [ ] **Neither "Section across" nor the collapsed bay is a section, and
      neither can be.** At mid-beam height everything outside the gorge is rock,
      so a true transverse section has nowhere to stand; and the beam is a box —
      two skins with an inner skin 17 m behind each and 30 m of void between —
      so there is nowhere more than ~17 m of solid to cut. You get a torn hole
      with floor plates hanging in it. **This is the third type in a row where a
      cutaway was attempted and could not read** (Forest Tower's shear, Forest
      Ring's crown wedge, now this). The pattern is clear: a section needs deep
      solid fabric, and none of these forms has any. Stop attempting cutaways on
      thin-skinned types; model a real interior or leave the opening dark.
- [x] ~~**The dropped span reads as a fairly intact white box**~~ FIXED (QA arcA): two torn pieces, lining, stubs, cross walls, debris in the break. on the gorge
      floor. `holeFn` at d=1 eats the faces less than intended at that grid
      resolution, so its new interior plates are barely visible. It needs the
      shell broken open at one end, not merely perforated.
- [ ] **"Both" is a poor shot and three attempts did not fix it.** Two 1 200 m
      cities cannot be framed at 50 deg from closer than ~3 500 m, where
      `FogExp2` at 0.00022 leaves transmittance 0.55. Legible but washed out,
      with both outer ends cropped. This is a general problem with the
      two-site showcase convention at this scale, not an Arcbeam bug.
- [x] ~~**The rockfall scar is the weakest ruin feature**~~ FIXED (QA arcA): bedded fresh face, portal linings holed where the scar took the rock, fallen portal frame. — smoother than the
      bedded wall around it, and the buried section it was meant to lay open is
      mostly hidden behind the portal frame. It is a rockfall beside the
      landing, not a cutaway of the buried city.
- [x] ~~Canyon walls are soft at close range~~ FIXED (QA arcA): wall grid 240x68 -> 420x80 (6 m columns); rooflights, benches and lamps on the decks; four different yard layouts. (13 m grid columns; gullies are the
      finest feature that survives). Roof decks are under-furnished — 1 200 x
      82 m of pale paving per beam. The industrial yards are the same layout
      four times, mirrored, which is obvious from the plan view.
- [x] ~~**Vegetation is the kit default**~~ FIXED (QA arcA): leaf-card trees, hedges laid as rows of leaf cards. and reads as toys close up; hedges are
      flat green boxes. The agent deliberately stayed off `foCrown`/`foBole`
      because they belong to another builder. **That restraint is correct per
      fragment but wrong for the kit** — see the shared-tree item below.
- [x] ~~**Both decays sit at 92% of ceiling.**~~ obsolete: 81% / 79% after QA arcA. The biggest single line item is
      moss: `MAT.moss` on `IcosahedronGeometry(1,1)` is 80 triangles a blob, and
      the ruin's moss and tree counts were already cut by a third to fit.
- [x] ~~`figures()` places people at y=0 on a gorge floor~~ FIXED (QA arcA): crowds on the banks at the floor's own height. at y=14–26, so the two
      ground-level crowds are knee-deep in it. Never visible from a preset.

## Plymouth (`--target plymouth`)

The residential mountain. Verified independently: 476 402 intact / 454 346
ruined of 700 000, worst 44 draw calls over 16 views, all six invariants PASS,
error panel clean, 23 registered volumes, 103 517 baked instances — the densest
type in the kit and the one furthest UNDER budget, because the dwelling detail
is 2-triangle panes on `MAT.dot` rather than boxes.

Measured, not estimated: 3 390 bays x 5 storeys = 16 950 cells on the outer
risers over 21 702 m of perimeter, giving 65 678 window/door panes, 7 303
balconies, 4 391 washing lines, 693 arcade arches, 188 stair runs.

- [ ] **The silhouette is more regular than a hill should be.** Four independent
      setback rates give real asymmetry numerically (summit centre offset ~25 m;
      crown 199 x 100 on a 732 x 524 base), but at distance it still reads as a
      stepped cone. A hill wants a spur or a saddle and there is none.
- [ ] **The light court does not read from overhead** — nothing in this kit
      casts shadows, so a 185 m shaft is just a bright patch from the zenith.
      The `Plan` preset is tilted 17 deg off vertical to get some depth into it,
      which is a dodge, not a fix. **This is a kit-wide consequence of having no
      shadows and will defeat any deep vertical void in any type.**
- [ ] **Everything is bright.** Decks are three material steps darker than the
      walls and still come back near-white under a 1.7-intensity sun. Lit
      windows cannot out-shine a sunlit wall, so this type's intended warm glow
      only works in the covered street and the court. Same root cause as the
      kit-wide "intact contrast is low" item.
- [x] ~~**The assembly hall is thin**~~ FIXED (QA arcA): two stoas and a 112 m campanile. — a drum, a dome, a colonnade and a portal,
      and it is the only civic object in a settlement of 17 000 homes.
- [x] ~~**The ruin is "intact with patches" above the slump.**~~ FIXED (QA arcA): eleven secondary failures, risers and maisonettes down onto the terrace below. Below level 6
      nothing has gone but fabric; a mountain abandoned for millennia would have
      lost far more terraces, parapets and maisonettes.
- [ ] (QA arcA: the mast has four guys; the terrace clutter has hash-picked variants, benches and pergolas. Still open: the crown's near end, chamfer correspondence.) Crown's near end is sparse and the mast has no guys; terrace clutter is
      seven item types on a weighted roll, so at 16 000 bays the eye starts
      seeing the same water butt; chamfer correspondence between levels is
      approximate (decks lerp between two octagons at equal arc length, which
      skews slightly at the corners — invisible at every preset).

### Bugs this type found in SHARED kit code (`stripRing` fixed; the entries still open below are not)
- [x] ~~**`stripRing()` aims each strip radially**~~ — FIXED in `src/36-decor.js`. It was true that a ring of light strips
      renders as a starburst of spokes pointing at the viewer rather than a line
      following the ring. Plymouth worked around it with a local tangential
      `lring()`; **the shared `stripRing` still has the bug** and every other
      type using it has the same starburst. The Forest Tower hit this too and
      carries its own `TAN()`/`lring()` for the same reason. Fix it once.
- [ ] **`stainsFromLedge()` is unusable on a rectangular plan** — it orients
      each streak radially, laying 22 m decals flat across the terraces. Only
      correct on a circular plan. **Half-fixed:** it and `ledgePoints`/
      `vinesFromLedge` now take an optional `(cx,cz)` so the radius and the
      streak direction are measured from the plan's OWN centre rather than from
      the builder's origin. That was a second, hidden instance of the same bug:
      the Hotel's crescent is struck from a point 63 m behind its origin, so
      the two directions are 43 degrees apart at the horns, the sampler ranked
      the two ENDS of the building as its outermost points, and every vine and
      every water stain hung off them instead of off the long face. Still
      radial, so still wrong on a rectangle; every existing caller passes
      nothing and is unchanged.
- [x] **`holeFn`'s `u` is multiplied by ~7 internally.** 2026-10-20: documented in API.md (the `holeFn` line: `u` is scaled by 4.5*scale inside, feed arc length / ~216); no behaviour change. Fed a `u` normalised
      over a 2.3 km perimeter it ate 330 m rectangles out of whole terraces.
      Callers must feed it arc length / ~216, which is documented nowhere.


## Launch (`--target launch`)

The city that meant to leave. Verified independently: 417 072 intact / 473 360
ruined of 700 000, worst **55** draw calls over 18 views (the highest of the
four new types, still far under 900), all six invariants PASS, error panel
clean, 45 registered volumes.

The ruin is one quaternion: the whole vehicle group tilted 0.082 rad about a
pivot at the throat, so the shroud tip swings 62 m off axis, the skirt rim goes
20 m down and 10 m THROUGH its own apron, and the collar, clamps, mast and gash
all follow from that single rotation rather than being modelled separately.

- [x] ~~**Everything facing down is brown.**~~ FIXED for Launch (QA arcA): `lxBounce` on its bell and local skin/plate clones. FIXED KIT-WIDE (shared-code round): `soffitChunk` in `90-scene.js` patches the hemisphere term in `lights_pars_begin`, so every lit material's downward faces take the ground colour's luminance x1.3, neutral and slightly cool, instead of 0x6a3a2a; walls keep the warm term. (Chosen over applying `lxBounce` to BOXC/SLABC/PLATE: one patch reaches every material, and composes with the per-material hooks.) The hemisphere light's ground colour
      is 0x6a3a2a and nothing casts shadows, so collar soffits and the plug
      ceiling read warm brown. Dropping `lxBell`'s metalness from 1 to 0.5 put
      the diffuse back and helped — a fully metallic soffit with no envMap is
      flat brown — but this is mitigation, not a fix, and it affects **every
      type with a large soffit**, not just this one.
- [x] ~~**Six-fold symmetry is exact**~~ FIXED (QA arcA): six tower heights, two with a second jib. — six trenches, masts, towers and umbilical
      bearings. From directly overhead it is a perfect rosette; only the three
      spheres and two ramps break it.
- [x] (QA arcA, all four parts FIXED: scoops closed with cheeks, payload stack in panels with bays out and a spine, the fallen mast head and towers are lattices lying on their side, a fifth of debris is torn plate.) ~~Scoop back walls are single surfaces with no thickness — blast walls from
      the ground, thin dark sails from overhead. The payload frame inside the
      broken shroud is a smooth lathe. The fallen mast head and downed service
      tower are chains of jittered beams: wreckage at distance, a scribble up
      close. Trench slag, apron debris and crater rubble share one hue band with
      no concrete/metal distinction.~~
- [ ] **The six flame-trench volumes are the thinnest in the registry** (27
      probe samples each) because the trench geometry is inside one merged mesh
      and only its `kput` coping contributes points. They pass, but they are the
      closest thing in the kit to a false negative on
      `registered-volumes-non-empty`.
- [ ] "Look down off the top terrace at the pad" is **geometrically
      unachievable** and was dropped: from 8 m above a 20 m deck the deck fills
      the downward view before the parapet does, and raising the camera enough
      to clear it stops it being a view from the terrace.


## Arcoindian I (`--target arcoindian`)

The cliff-topography arcology. Verified independently: 314 236 intact / 309 590
ruined of 700 000 — the lightest of the new types by a wide margin — worst 69
draw calls over 16 views, all six invariants PASS, error panel clean, 56
registered volumes.

**Measured against the sheet, not asserted:** height 220-450 m exactly (lowest
terrace deck 230, tallest tower top 450); surface covered 101 498 m2 = 10.15 ha
against the sheet's 10.5, 3% under, integrated on a 4 m lattice.

**THE SAGITTAL SECTION WORKS** — and it is the only cutaway in this kit that
does. Five types tried and four failed, for the reason logged against each: a
section needs deep solid fabric and a shell has none. A city excavated into a
massif has nothing but. Three things made it, two of them failures first:
reveals (17 m, four-sided, off the same rectangle list as the holes — without
them 900 m of rock read as card); a stair shaft crossing the levels (four
unrelated windows in a cliff is not a section); and FORCING the cut — the
chamber walk stopped wherever `rr(56,104)` put it, so the intact variant showed
one chamber on the plane and the ruin two. The section was luck until levels
reaching the cut plane were made to land on it.

- [ ] **The massif reads as a rectangular loaf from the hero view** — flat
      plateau, straight vertical cut, no spur or re-entrant along 1 900 m of
      escarpment. The single biggest remaining weakness.
      *Improved (qa/arcB.md):* four amphitheatre bays west of the cavern, the
      west taper in three benches, and a bedded-sandstone rock texture.
- [ ] **The vault light-well collars read as objects stuck to the ceiling.**
      Four attempts (flared bell, small flare, flush rim with a bright bore).
      Root cause is not fixable in this type: an unshadowed sun plus the
      hemisphere's warm ground colour lights anything hanging under a roof. The
      POOLS on the deck carry the idea instead and do work — a radial-falloff
      additive disc. Flat pale discs read as paper dropped on the deck.
      *Improved (qa/arcB.md):* no rim, bore seated at the lowest roof point,
      lined near-black in the ceiling's hue. Still reads as a shape.
- [ ] Plateau is thin (a haul road, spoil, scrub over 1 700 x 1 300 m); the roof
      fall is angular now but still too uniform; pod stacks are acceptable, not
      good; trees are the kit default.
      *Partly fixed (qa/arcB.md):* caprock plateau material and 16 tors; the roof
      fall is a fan with power-law sizes. Pods and trees unchanged.
- [x] **A `roofY()`/shell disagreement nearly shipped** (fixed): `roofY()` returned the
      smooth Bezier while the built vault adds up to 23 m of noise, so three
      light shafts hung ~15 m below the ceiling with `--assert` green. Now both
      call one `roofN()`. Another entry for the placement-error list.


## Arcoindian II (`--target arcoindian2`)

The half-cave. Verified independently: 328 222 intact / 337 000 ruined of
700 000 — **48% of budget unused** — worst 47 draw calls over 17 views, all six
invariants PASS, error panel clean, 65 registered volumes.

**Measured against the sheet, not asserted:** height 280-340 m from two
constants (SILL=340 is the cave floor, so the city stands 340 m over the water;
CROWN-SILL=280 is the hollow's own height). Surface 85 536 m2 = 8.55 ha against
the sheet's 8.6, integrated on a 4 m lattice. The quay and shaft landing (4.8 ha)
were deliberately EXCLUDED — 3.9 ha of dock at the bottom of a 430 m drop is not
what the sheet means by covered surface, and folding it in would have flattered
the figure by half.

**The sagittal section works and is the best thing in the type** — a master
joint cutting rock, plateau, reservoir, three galleries, a passage, a light
well, a 340 m access shaft AND the lens, whose cut face is itself lens-shaped
with the bands stacked in it. Levels CANNOT miss the plane because they are
horizontal planes rather than an RNG walk — that is the fix Arcoindian I had to
find the hard way, applied from the start.

- [ ] **A plan view of this city is geometrically impossible.** The lip is at
      (y 564, z +64) and the lens's middle at (y 480, z -200): the steepest
      sight line clearing the brow from outside is **17.6 degrees of
      depression**, and from inside the hollow the ceiling is only ~113 m over
      the deck, capping it near 25. Five camera positions were tried. The
      sheet's fourth drawing is approximated, not built — this is inherent to
      an overhang, not a fixable preset.
- [x] ~~**The cliff face reads as smeared mud at close range**~~ (fixed by
      `TEX.aiRockTx`, bedded sandstone, qa/arcB.md) — six noise terms,
      brown blotches at 100 m. The worst material read in the type.
- [ ] The lens's flanks are blank over ~150 m; the access shaft is a blank pale
      column except where the joint lays it open; the gardens are a hedge row
      rather than the fan the source comment claims; the sun court floor and the
      roof-fall scar are coarse (the scar is a stepped quarry terrace, not a
      rockfall); the rim plateau is still thin over 1 900 x 1 100 m.
      *Mostly fixed (qa/arcB.md):* flank window rows, slot windows on the access
      shaft where it stands free, the garden beds laid along the fan's rays,
      caprock and tors on the plateau. Still open: sun court floor and scar.
- [x] ~~**The ruin is "intact with an overgrowth pass" at distance.**~~ Fixed:
      the lens's west flank has sheared off (qa/arcB.md). The vault
      bite, deck block field, dropped bridge span and snapped water shaft all
      read close up, but the hero ruin is not obviously 5 000 years older.
- [x] ~~`RIVZ`, `inLens` and `NLU/NLV` are dead locals in the source.~~ `inLens`
      removed, `RIVZ` already gone, `NLU/NLV` are in use.
- [ ] **360 000 triangles of headroom per decay.** Spend them on the flanks, the
      cliff-face relief and the plateau, in that order.

### What reading the shots caught that --assert did not
A 3 m slot punched clean across 900 m of the joint plane (`lth` returns 0
outside the lens, so the test was true at every z) that looked exactly like a
texture band and survived two screenshot rounds and one wrong fix — settled only
by raycasting the face and watching the ray exit the far side of the massif.
A river buried under its own bed. A reservoir built inside out as a cone, and
then capped by its own plateau. A stalk cut flat at its centre so it poked out
at the back and left a 23 m gap at the front. Water shafts buried 18 m. Light
well collars reading as flying saucers — **and the rim was never what you were
looking at**: the lining is a mid-brown and the hemisphere lights it happily
through 90 m of rock; void-black for the first 55 m of bore fixed it.


## Lighthouse island (`--target lighthouse`)

Skyscraper J's Whorl re-proportioned as a 234 m lighthouse on a cliffed island
in its own sea (`src/89n-lighthouse.js`, seed 9790+d, kit row z=28800). The
first moving thing in the kit: the beacon is swept by the `tick()` frame hook
(`10-core.js`, called from `92-camera.js`). Verified 2026-10-01: 117 568 /
90 460 / 118 678 / 118 560 per decay 0/1/2/3 of 400 000, worst 104 draw calls
over 16 presets, all six invariants PASS, error panel clean, 29 registered
volumes; the beam's `rotation.y` advances frame to frame. Details in
`targets/lighthouse/NOTES.md`.

- [x] ~~The berm's outer slope was culled with the seabed~~ (anything under
      WL-.7 counted as "under the sea"), so the sand rim stopped at its 1.8 m
      contour in a 4 m staircase. Culled only inside the basin now. **Any
      builder that culls hidden ground by height must also ask which side of
      the waterline's rim it is on.**
- [x] ~~The ravine path was flagstones draped on a 50 degree slope.~~ It is a
      three-flight cliff stair on a carved terrace now, down to the jetty deck.
- [x] ~~Floating: ruined gallery rail posts and shards over roof holes,
      ruined lodge chimneys on holed roofs, the toppled tower's rubble 30 m
      out over the sea, the mole lamp off its rounded cap.~~ None of these
      tripped `--assert`; a downward-ray probe over every instanced item found
      them (it is in the target's NOTES; it is not yet an invariant).
- [ ] The stair's terrace is cut with the 4 m ground grid: between flights
      the ground is a steep stretched face, not a built retaining wall, and
      the flights have posts but no parapet.
- [ ] Cliffs are a smooth 4 m heightfield: no overhangs, no sea stacks.
- [ ] The sea is Lambert (GGX blazed white with the fill light): no sun glint;
      only the beams move.
- [ ] The ruined lantern's astragals stand as loose bronze helices.
- [ ] Beams re-aim on any camera jump over 250 m in a frame (fast WASD at a
      large orbit counts). Screenshots are taken ~900 ms after a preset, so the
      beam is up to ~.4 rad past its re-aim angle (less under software GL,
      where each frame's dt is clamped), not exactly at it.
- [ ] Kit target: the toppled site's ruin greening (RUINS radius r*1.4 = 420,
      from the shared `targets/kit/89z-rows.js`) extends past its 308 m berm
      as a yellow-green smear. The `lighthouse` target uses 300.

## Cutaways — the sixth attempt, and this one reads

- [x] ~~Skyscraper A's ruined and toppled variants showed a dark hollow, not a
      section.~~ Both halves of the lesson the other five types paid for were
      broken in `buildSkyA` at once: **the inner shell had no `hole` argument
      at all**, so it stood intact behind every tear in the outer skin and hid
      the floors; and **the floor plates were 0x2a2c30 against a 0x2a2622
      lining** — dark on dark, the exact failure logged against the Forest
      Ring. The inner lathe now takes the SAME predicate as the outer at a grid
      fine enough to line up with it (80x56, was 64x40), and each plate is pale
      concrete with its own dark soffit 1.5 m under it. `Toppled A` now shows a
      stack of floor/ceiling/void in the open top of the stump.
- [x] This works here because a 420 m cone has 80 m of diameter to cut through.
      It does not contradict the standing rule from Arcbeam — a thin-skinned
      form still has nothing to section. - 2026-10-20: explanatory note, nothing open.
- [x] ~~Only Skyscraper A was done.~~ Towers QA round 1: B, C and G punched too; D and H already were. The other seven towers all still have an
      unpunched `MAT.guts` inner lathe and dark floor plates, and will all read
      the same way. It is the same two-line change in each.

## Cross-cutting, and now overdue

- [x] ~~**A dead window is a fixed pale grey, not a dark one.**~~ `cell` is
      `MeshBasicMaterial`, which is right for a window that is on and wrong for
      one that is off: an unlit material ignores the scene, so a `DEAD`
      instance colour renders at about 60/255 whatever the light is doing. In
      daylight that passes for a dark opening and nobody had ever looked at it
      in the dark. Put the scene into night and every dead window on the tower
      became a panel BRIGHTER than the wall around it. `cellD` (the same box on
      `MAT.winDead`) is the fix, used by The Project. **`cell`, `strip`, `dot`
      and every other `MAT.dot`/`MAT.strip` item in all 33 types still has
      this**, and it will show the moment anything else is looked at at night.

- [x] ~~**One shared tree.**~~ DONE — `leafCard` in `src/34-kitdefs.js`. Three types had independently hit the same wall:
      `foCrown` (Forest Tower), `frCrown` (Forest Ring) and the kit default
      (Arcbeam) are all coarse at eye level, and Arcbeam duplicated the problem
      rather than reuse a neighbour's item because per-fragment ownership said
      not to. A single good tree in shared code — not a displaced icosahedron —
      fixes all three at once and stops the fourth type repeating it.
- [x] ~~**A cheap 80-triangle moss/foliage blob is the top budget line in two
      types.**~~ Fixed by the same change. **THE NUMBERS**, measured before and
      after, heaviest decay of each type:
      forest 693 652 -> 531 232 · ring 672 852 -> 550 668 ·
      arcbeam 646 314 -> 491 668 · launch 482 550 -> 444 142 ·
      plymouth 476 402 -> 449 262 · darco 275 732 -> 258 300.
      **About 522 000 triangles across six types, and the foliage looks better
      rather than worse.** Every budget crisis went with it: ring was at 96% of
      ceiling and is now 79%, forest was at 99% and is now 76%, arcbeam 92% to
      70%. The lesson worth keeping: the canopy was never short of triangles, it
      was spending them on the wrong thing — geometry cannot make a leaf edge,
      and an alpha channel can.
- [x] ~~**`jscheck.py` belongs in the repo.**~~ Installed at `./jscheck.py` and
      documented in README as a required step between `build.py` and
      `verify.py`. It hands `build.py`'s own `.syntax-<target>.js` to headless
      Chromium's `new Function()`, which parses and compiles without executing:
      measured at **5.2 s on the 9 993-line launch build** against a ~7 minute
      verify round. Three agents relied on it from a scratchpad that would have
      been deleted with the session.
- [x] **`beam(name,a,b,w,dp)` — `w` is the beam's DEPTH, not its width.** 2026-10-20: documented in API.md (the `beam` line, pointing at `rbeam`); parameters not renamed.
      Verified in source: it emits `kput(name, mid, q, [w, L, dp])` where `q` is
      `setFromUnitVectors(+Y, axis)`. For a HORIZONTAL beam that shortest-arc
      rotation carries local X onto the vertical, so `w` sets how deep the beam
      is and `dp` how wide. The launch agent had it backwards for most of its
      build and shipped 175 m access bridges 9 m tall and 4.6 m wide — a camera
      placed on one was inside a box. Checked the Forest Tower: its beams are
      all near-square (5.2/5.6, 4.4/5.0, 3.0/3.4), so nothing there is visibly
      wrong, but any caller using a deliberately flat section has it flipped.
      Rename the parameters or document them.
- [x] ~~**`build.py` wrote the wrong script block to `.syntax-<target>.js`.**~~
      It used `rsplit('<script>', 1)`, which assumes the bundle is the LAST
      script in the document. For the `kit` target it is not, so the file
      written was a 22 KB tail that does not parse alone, and `jscheck.py`
      reported a SyntaxError on a build whose error panel was clean and whose
      invariants all passed. Now takes the largest script block. A false
      positive on the project's only real syntax check is worse than no check —
      it sends you hunting a bug that is not there.
- [x] **`build.py`'s reseed scan does not skip comments.** 2026-10-20: the claim scan strips whole-line `//` comments and `/* */` blocks (`RE_JS_COMMENT`) first; the seed check passes on the current kit. Writing a rejected
      `reseed(NNNN+d)` call literally in a header comment creates a phantom
      seed collision that fails the build for every target. Paraphrase seeds in
      prose, or teach the scanner to strip comments.
- [ ] **No invariant can see a placement error.** Between them the four agents
      shipped, and caught only by reading a render: furniture buried inside the
      mass with its roofs poking through; tank spheres pushed to a merge list
      after that list was merged, so only their fittings drew; a trench cut 3 m
      wider than the trench, leaking the green ground plane along six lips; a
      hexagonal berm toe against a circular apron skirt, leaking a 60 m annulus
      of green on three bearings; a crater with no floor. `--assert` was green
      through every one. **Reading the shots is not optional and never has
      been.**

## Found by Ys (Oct 2026)

- [ ] **Skyscrapers A, B and C have no stairs between their floor plates.** The ruined bodies carry a
      pale plate every 8, 5 and 7 m (`52-sky-abc.js`, the cut-section blocks) but nothing joins one plate to
      the next: no stair, no ramp round the core. Ys enters a drowned tower through a grown pod at one
      plate and can walk only that storey. Add a stair per tower (keep the plate heights and the hole
      predicate: a stair must not be eaten by the decay holes), then Ys re-vendors `52-sky-abc.js` and
      re-applies its three helpers at the top of the file (`ysPodiumR`, `ysWallHole`, `ysCutY`; see
      `settlements/ys/KNOWN_ISSUES.md`). The same holds for D–K wherever they carry plates.
## Shared-code round (2026-10-01)

- [x] **Kit rubble read as pale eggs** (QA arcB). `rubble` is Arcoindian's knocked-corner block (`stoneBlockGeo()`, 12 tris, was a 36-tri dodecahedron) on a mottled stone map (`MAT.rubbleK`) under the same instance tints.
- [x] **Openings read mid-grey.** `MAT.dark` is near-black in the kit (0x0a0b0d, set in `34-kitdefs.js`; core/materials untouched). True dark SURFACES that used it (conduit `tube`, bunker `finW`, radar wings and mast, dish backs) moved to `MAT.darkSurf`, the old value. The engines' dark cores stay on `MAT.dark` (they are voids under plates).
- [x] **`meshMerged()` dropped vertex colours** (QA arcB). It keeps `color` when every input has one, or when the material draws vertex colours. Vashtir's private `spMerge` is NOT retired: Vashtir was being rebuilt by another agent this round; it can now be replaced by `meshMerged` with its `*V` materials.
- [x] **`apron()` had no material override** (QA arcB). `apron(...,hIn,mat)`.
- [x] **The roll-fixed beam was private to the Ring** (QA arcA). `rbeam(name,a,b,w,dp,c)` in `38-helpers2.js`; `beam()` unchanged.
- [x] **Glass shards read as "V" marks in very large openings** (coordinator; Skyscraper K's ruined base). `civShardAt` draws no teeth in an opening over 9 m a side or 40 m2 (a pane that big fails whole). Position-hashed, so nothing else moves.
- [x] **Proof the pure refactors changed nothing:** dist hashes necessarily change (the source is in the page), so the proof is a geometry hash per scene group (positions, normals, uvs, indices, world matrices; instance matrices and colours): on a scratch target of House D-F, Amphitheater, Foundry (domMould, holeFn without `foot`, meshMerged, apron) every group is bit-identical before/after; on the Ring every intact group is (rbeam), only the ruin differs (the foot term, by design).
- [ ] The soffit fix is a global shader patch: a builder that painted its own shade in (Arcube, Arcoindian II, Ledge, Wing, Hill) now gets neutral light on top of its painted grey and may read a step lighter underneath than it was tuned to. Not re-tuned this round.


## The Funicular (`--target funicular`; `src/8ap-funicular.js`, taken by Verge)

- [ ] Funicular concrete needs `TEX.concrete` (54-mat-concrete.js). Verge's bundle does not list that fragment, so there the
      piers, deck and stations render a flat stained grey with no board marks. Either bundle 54 or accept the grey; no new
      texture is needed. (core/materials/68-mat-v5.js reads TEX.concrete too.)
- [ ] Funicular: no sand drift, scree or plants on the ruin yet; no night state (nothing burns in it); the stairs mesh is one
      merged mesh per draw() call and is not chunked for LOD.
- [x] The deck is not in `blocks`: a host walks it through `walk` (or `deckY`). Blocks are vertical solids only.
## Ancient hosts (`--target hosts`, `src/8ap-host-*`)

- [ ] **No stairs between plates**, as on A-K (see "Found by Ys"): a way-in pod opens one storey only.
- [ ] **Sandstone and travertine are tinted board-formed concrete** (`TEX.concrete`): the Arcades (`HAC_MAT`) and the
      Bell Hall (`HBH_MAT`) read as coursed stone at a distance and as boards up close. The library now has both sets,
      `stone.sandstone.ashlar` and `stone.travertine` (Ys wires them on its hosts); the kit itself has no `materials.json`
      yet, so its own pages still draw the tinted concrete (2026-10-06).
- [ ] **The kit's `skyPlinth` ignores `ysPodiumR`**, so in the `hosts` target the Facet's podium does not shrink in the
      "as a host" row (Ys's adapted copy does). The Bastion's base and the three mid-rise podiums shrink there.
- [ ] **The Arcades' arcade walls are instanced** (`hacArcade`): decay holes and `ysWallHole` do not open them. They are
      open arches already; a way-in at a pier is bedded against the pier. A cut level shows pier stubs instead.
- [ ] **The Bell Hall's pods stop under the great drum's roof** (26 m): `avoid()` knows only the height, and the
      bearings that reach the great drum would find nothing above it. The tall drum's upper 10 m takes no pod.
- [ ] **The Capsule Stalks' generic pods** root only on the centre stalk's smooth bands (its studded bands, the two
      bridges and the disc are avoided). `sockets(d)` does not know the cut: Ys drops sockets above the stump's top.
- [ ] Rooms behind the openings (`skyRooms`) use each plan's inscribed radius, so in the Facet's corners and the
      Bastion's chamfers the fittings stand well inside the lining.
- [ ] Looked at only at the kit's `HOLES` (1 at decay 1); Ys builds hosts at .4, so its stumps keep far more wall.
- [ ] **The shared Ancients MAT takes library sets** (`KMAT.bindMat` with `KMAT.ANCIENT_TILES`; materials.json), except `rust`,
      which stays procedural: the library rusts smear into stripes on the stretched beam and tank UVs. ?mat=proc shows the old look.

## The Sanctum (`--target sanctum`, `targets/sanctum`, the owner's form, 2026-10-22)

- **Shown as the Heirs keep it only**: no as-built Ancient row, no ruin, no interiors, no Godot export check yet. The
  solid's faces are the Podium's wall skin under bands and great lancets; the atria, the passages and the roof garden have
  no people, terminals or furniture. The palace blueprint (`kits/eternian/palace/BLUEPRINT.md`) is the first form's.
- **The solid reads as one block from the front** (a 533 m face of one skin): a second pass could vary the bands by
  height (the Heirs' ranks) and hang more on the rounded corners.

## The Podium (`--target podium`, `targets/podium`; the Sanctum until 2026-10-22)

- **Renamed, not redrawn**: the owner set the spiral drum aside as its own arcology when the Sanctum was redrawn. Its
  `kept` row is the first palace design. Its internal prefix `sn` and the `MAT.sn*` families keep their names (the
  Sanctum reads its skins).

- **`culture:eternian` is not in the core/tags vocabulary.** The Sanctum's records (heads, terminals, banners, the
  wall, the pavilions) carry it, so `KTAGS.sanctum.audit()` counts about 450 unknowns. It is the Eternian kit's P0
  (`kits/eternian/PLAN.md` §11): the culture goes into the catalog's `FURN_CULTURES` with a culture file and into
  `52-core-tags-vocab.js`, and every build that takes either is rebuilt. Until then, the one unknown is expected.
- **The owner's Eternian sets are wired** (2026-10-20): onyx, alabaster, titanium, the pierced screens, the talking
  heads, the sign, the circuit mazes and the face frieze, as `own` families (`sn*` in `materials.json`: the Sanctum's
  alone, so a host vendoring the kit's pack keeps its bytes). The extra takes are alternates picked per bay. Still
  procedural: the drum's wall, the pods' and bays' glazing, the plate glass; the heads' gold, silver, bronze and
  gunmetal are flat metals (the library's `metal.*` sets want binding per instance colour).
- **The faces read soft at a distance**: the faceted head is ten rings of eight points, flat-shaded; past ~300 m the
  planes merge and a head reads as an egg. The Eternian kit's head generator (its P2) replaces it.
- **No ruined state, no interiors, no Godot export check yet.** The Sanctum is shown as built and as kept; the arches'
  halls have terraces and a back wall, no rooms.
- **Kit-wide, fixed on this page only:** the dome is drawn after the ground with no depth write, and the far plane is
  12 km, so a wide shot shows a black band past 9 km. `coDraw` patches it for its own page (`sky.renderOrder=-1`, far
  30 km). The sky shader's own black band below the horizon (`pow(h,.55)` with h < 0) is fixed kit-wide in `90-scene.js`
  (`pow(max(h,0.),.55)`, 2026-11-15).

## Span's pieces (`--target span`)

- [ ] The pieces stand on stand-in rock (`spanRock`): their fit to the real canyon (benches, rims, the Cross's abutments)
      is settlements/span's SP3, on the biome kit's carve.
- [ ] Bands are straight: Span's galleries follow a straight Deep Reach, but a curved run (a bowed plan) is not drawn yet.
- [ ] No interiors behind the ribbon windows (a dark void box behind a broken pane); the Cross's rooms are
      settlements/span's SP6 on `kits/ancients-interiors`.
- [ ] The Cross's keel piers are plain boxes and its belly a single lens; the concept's hangars-and-works floor below
      is the floor's pieces (hangars, tanks, works) still to draw from existing builders.
- [ ] The portal's hood is broken by hash in a ruin; a toppled mouth is a rubble mound, with no collapsed lining slabs.
- [ ] Dalab's own additions (the Line, salvage parapets, gates in the portal) are not here: they are the Dalab set's, in
      settlements/span (SP4). The rehabilitated state is the kit's generic `repairPass`.

## The industrial set of Engines (`--target engines`, `targets/engines/8aj-engines3.js`; the owner, 2026-11-10)

Ten more machines after the owner's two reference sheets (the Coil, the Procession, the Mortar, the Vigil, the Receiver, the Loom, the
Iris, the Hive, the Star, the Abacus), north of the first ten on the engines sheet. They live in the target's folder, so they reach
`engines.html` and the Ancient's Valley's Yards (which reads the fragment by path), no other target.
- [x] **The quality pass (the owner, 2026-11-10: "focus on disconnected geometry and make sure detached pieces lie on the ground properly").**
  core/ruins (`KRUINS`) measured each engine on the sheet: the Coil's snapped pipe stubs hung 40 m over the pipes they broke from, its deck lights
  and the Procession's stood off their rims, the Procession's machinery off its rings' inner faces and three plates in its broken ring's gap; 8ah's
  `enDebris` stood its plates at 0.12 of their size whatever the tilt (some sunk 5 m, some lifted), and the fallen tubes, cylinders, beads, sails
  and boxes sat at fixed heights. Now every wreck is seated on its lowest points (`enSeatY`; `en3Debris`, 8ah's scatter seated), the stubs
  rise from their own tops, the lights sit on the rims, the Vigil's broken capsule leans from the podium to the ground, and `91y` watches the ten
  with `KRUINS.watch`: the shared harness asserts each (no floater, every wreck within 0.3 m above to 1 m below the ground) with the module's
  self-test as its negative.
- [x] **The first ten engines (8ah, 8ai) watched too** (the owner, 2026-11-10: "fix the first ten"). `enDebris` seats every plate on its
  lowest points (`enSeatY` moved into 8ah; tilts within 0.18 rad, the same draws, so nothing else moved) and so does the Harrow's thrown
  track; track shoes are 5 m on their 5.2 m pitch (at 4.5 m the check read the chain as broken, and the Harrow's hull as hung in the air);
  the Harrow's counterweight arms are bolted to deck 2 by a bracket each, its boom cables hang from the bottom chords; the Strider's shin
  sits in its pad and the toes on the pad's rim (the lifted foot was three loose pieces); the Sleeper's cables hang from the socket's rim;
  the Carapace's two fallen shins are seated. `91y` watches all twenty (the Harrow over 470 m, past its fallen wheel).
- [ ] **A first pass, decay 1 only checked.** Each builder takes d like the others (whole at 0), but only the ruined state has been
  looked at. The masses are plain meshes (a hundred to an engine, the Star and the Abacus the most): a host merges them by material
  (the Yards does, `stations/yards/70y-host-yards.js`); the sheet draws them as they are (about 400 calls in the industrial view).
- [ ] **`MAT.dark` is a pale plaster in this kit** (the "no dark voids" round above), so the set brings its own dark iron (`EN_IRON`,
  a plain MeshStandardMaterial, not a library set): the Iris, the Hive's core, the Mortar's sphere and barrels, the Star's caps.
- [ ] **The kit's `qEuler` turns about the world's axes (XYZ)**, so a plate on a sphere or a leaning sail is placed with `enQn` (a turn
  from the face's normal); the earlier engines' plates are untouched.
- The Coil's sails are plates, not the reference's triangles; the Vigil's eyes are lit squares behind a round port; the Procession's
  inner machinery is boxes. Detail passes to come with the owner's eye.

## As built (the 2026-12-07 sweep: the as-built tool's runs on `claude/longsong-asbuilt` and `claude/asbuilt-checks-d324df`)

- [ ] **The plates keep no stairs, and their cores are not stacked** (`kits/ancients-interiors` `35-ai-plates.js`): a bar plate ends
  in a `core` room, but no stair is recorded between storeys. The as-built adapters link each core to the nearest core over it
  (within 15 m, overlapping: `coreLinks`), and still Arcodiga has 3,280 of 3,319 rooms cut off (groups 439 to 400) and Stonebow
  5,808 of 5,912 (the bow's bars shrink from 220 to 92 m half-length, cores at the ends): successive storeys' cores do not stand
  over each other, and no stack reaches a storey with a street door. The plans need stairs (`B.stairs[].rooms`) or stacked cores;
  kits/interiors' life nav needs them too. Every target on the plates: Arckibuz, Theodiga, Arcoforte, the interiors row.
- [ ] **The ruin pass closes doorways**: `8zz-interiors.js` `interiorPass` draws a broken partition's stub with `door: null`
  (Arckibuz 66, Arcodiga 259, Stonebow 374 "not opened"). Fixed on `claude/peaceful-sanderson-f67235` (c3a23b153, not on main
  yet): the stub keeps its gap with no leaf, no stub rubble within the door's half-width + 0.8 m, and the interiors pass clears
  ruin scatter and rehab salvage (`rubble`, `shantyBox`/`shantyRoof`, `waterButt`) from every planned doorway in any state
  (`AIK.DOORWAY`). The same `door = W.broken ? null : W.door` is still in `kits/arcoforte` and `kits/cascade` (their
  KNOWN_ISSUES). Arckibuz still has 130 door findings: 106 "way out comes out in enclosed space no room claims" and 25 "runs
  into mesh beyond its own wall line", mostly the dormant wing's grid-plate bays (`akb.pe.s1.b*`).
- [ ] **Arckibuz does not go through `interiorPass` the way other targets do**: `8zz4-arckibuz-host.js` wraps it, the refurbished
  core is passed as `d:5` (intact, so `d>=1&&d<=4` ruin-only logic skips it), and the dormant wing was passed `mark: {}` (nothing
  the builder dropped there could be cleared). Read a target's host before assuming which state's path it takes.
- [ ] **`build-manifest-*.json` come out modified by line endings alone after a rebuild on Windows** (`git diff` empty): don't
  stage them.
- [ ] **Arcoforte draws a cutaway unit's partitions only when the unit is opened** (`ensureUnitView`) and marks them probeSkip: a
  probe must open every unit (`ARCOFORTE_HOST.showUnit(cu, top)`) and read `af:storey:*` despite probeSkip.
- [x] **`kput` threw on the retired `figB`/`figH`**: 9280ab8dd removed the `kdef`s but about 85 `kput` callers remained across 28
  fragments and their vendored copies (the Podium among them). Fixed in 9691a2eb8: a guard in `kput` in the 10 copies of
  `30-kit.js`, each caller keeping its `rng()` draws (`check_vendor`: 0 over baseline).
- [x] **Theodiga today: the scrap houses' interiors were planned inside solid battered blocks** (the leaf stood on the face).
  `hollow=True` in `th_xak()` changed no finding and was reverted (hollow mode does not cover the scrap set's `xBatW`:
  `kits/xanadu/README.md`); fixed by door cuts on the flattened prototypes, `settlements/theodiga/src/8ay1b-th-town-doors.js`
  (6f5265dbc). `settlements/theodiga/KNOWN_ISSUES.md` holds the dam's open items.

## Sweep 2026-12-08 (`SWEEP-2026-12-08.md`)

- [ ] **arcoindian3 fails `registered-volumes-non-empty`**: the Great Barrel-Vault Conservatory, intact and ruined, are empty
  volumes. Pre-existing (the page matches the baseline). Look for any target that registers a volume before its builder draws it,
  or skips drawing it.
- [ ] **Hub 01's verify reads STALE PASS after a single-target build**: `build-inputs.json` records only on a full kit build (a
  `--target` build writes it short). Hub 01 and Hub 02 are verified on SwiftShader only: a GPU verify and a full Ancients rebuild
  are owed.
- [x] **Fixed in 73298b6c7 (Hub 02)**, each a pattern to check elsewhere: the dome-hole seed changed per state
  (`src/8aq-hub01.js:645`, `12125+(bd?k:0)`: a variant branch must not reuse a seeded call differently between states); the
  `dead` clip posed at t = 0 kneels (`targets/hub02/91x-hub02-dead.js:17`: take `.999`); BUILD RULES' "generative fragment with no
  builder" for a new non-rng draw fragment (`build.py:483`, the `DETERMINISTIC` list); VIEW-NAME FAIL on an apostrophe in a preset
  name (`targets/hub02/91z-views.js`).
- [ ] **The kit's door voids (`drVoid`) and lids stay pale in a burnt variant** unless remapped (Hub 02; `targets/hub02/NOTES.md`).
