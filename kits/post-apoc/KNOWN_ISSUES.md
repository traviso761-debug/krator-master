# Post-Apoc set: known issues

Open items are lines starting `- [ ]`; `build.py` prints them on every build.

- [ ] Cultural packs are stand-ins built from the brief (Iziz orange awnings, Voth banners, Republic triskelion); replace the glyphs with each culture's real sigils when settled.
- [ ] Animation compromises: cloth flutters in the vertex shader only, so its shadow stays still; cloth with no rule (the dock's washing line, sacks, hides drawn straight in `cloth` by a builder) does not move; door light spills sit at ground level (`rec.front` has no door height), so a door up a stair spills onto the ground below it; smoke puffs are unsorted billboards (fine at their low opacity).
- [ ] Corrugated roofs still sparkle at close range under the night point lights (the rib texture doubles as a strong bump map, `bump` 1.2-1.6 in `src/22-mat.js`); the long-range shimmer is fixed, this near-range glint is not.

- [ ] Furniture is the catalog's (FURNISH, `src/91f-furnish.js`): its pieces come in fixed sizes, so some differ from what the kit drew: counters are 3.1 m (the kit's ran 4.6-5.6 m across a box front), lamp posts 3.2 or 3.8 m (the kit's 2.4-5 m; gantry lamps are taller), crates 0.6 or 0.8 m, tyre stacks of 2, 3 or 5, tyre-ring planters 0.9 m (the kit's 0.72), water butts stand on the ground on a 1.1 or 1.4 m stand (the kit's stilts ran to 2.6 m; two downpipes were shortened to meet them), porch goods rails 2.6 m. Catalog glow does not flicker in the shader (its halos and pool lights still do).
- [ ] Still drawn as geometry, though arguably furniture, for want of a catalog piece: single loose tyres (pit obstacles, the cages' yard tyres; the dw-tire and bottle-cottage tyre steps are structure), the small 1.3 m kennel cage in the cages yard, bracket lamps under 2 m (the tug's mast, the dock crane deck, the cages' lookout), the mess hall's dinner bell, the fuel pumps (gen-fuel, dock), the granary's weighbridge, the farm shed's hung tools, bucket and wheelbarrow, buckets (watchtower, cages), the bottle cottage's window box, the two plate-hung spikes in the big man's forecourt (the two hubcap spikes are `pa_junk_totem`).
- [ ] Rooms the interior set plans are empty by default (the shop boxes, the smithy shed, the longhouse and mess halls, the mess kitchen, the throne bay, the granary's loading bay): `?interiors=1` furnishes them. The interiors run for top-level placements only, not for the buildings a compound's slots place.

## By design

- Rust weathering is heavy by request (`WEATHER` in `src/22-mat.js`); metal is now matt (roughness ~.9, metalness ~.08) so dusk and moon light do not glaze it. Doors use unweathered `plain` paint so they stay readable against rusted walls.

- [x] Collision and nav are coarse by design: colliders are oriented boxes (cylinders, tyres and domes boxed, beams and poles skipped, so deck posts, rails and lamp posts do not block); the nav grid is 0.5 m, 2.5-D (up to 4 levels a cell), with a 0.6 m step, a body band of 0.45 to 1.55 m (lower parts are steps, thin lintels above are ignored) and no headroom test on stairs. Doors are checked for an approach from open ground, not walked through: interiors are not guaranteed connected. - 2026-10-20: by design, nothing open.
- [ ] Rotated compound slots: the footprint check swaps w and d for a quarter-turned site, but measures in the compound's frame only when the compound itself stands at ry 0 (as in the showcase).

## Fixed / measured
- Furniture placed from the catalog (2026-10): 894 pieces in the showcase (61 harvested `pa_*` keys plus `scrap_poor_table`, `scrap_trade_grindstone`), about 320k triangles in ~20 merged meshes, no missing key. Every helper and builder that drew furniture now calls FURNISH and still draws the random numbers its drawing drew: every def, variant (0-2) and culture pack (generic, iziz, voth) draws exactly the same count and ends on the same seed as before, so no structure moved or changed colour. The catalog's sRGB vertex colours are converted to linear for this renderer. Kit bugs the catalog pieces fix: the lg-stack shop counter no longer stands half in the box wall, the farmhouse rocking chairs stand on the veranda (they were sunk in it), the fuel store's two top drums stand on the drums (they hung over the gap), produce sits on its crates, plants stand on the plank beds' soil, the longhouse's porch bench no longer blocks a back door. The smithy's forge smoke stack is gone with its forge.
- Front doors: no building is on the default any more (`verify --assert` fails `front-door-not-default` if one is). `entry(x,y,z,w,h)` marks a leafless entrance: the shops' service counters (food, armour, tinker), the weapon shop's gate gap, the smithy's open bay, the warehouse's middle roll-up door (on the dock), the shaman hut's doorway, the arena's tunnel mouth (was the ticket booth door). `rec.front.local.y` is the threshold height.
- Collision and path data: `rec.coll` (solids, floors, ramps, ladders, water) for every building, collected automatically from the engine primitives; `_api.colliders()`, `_api.nav()`, `_api.navAt()`, `_api.showNav()`. `verify --assert` checks `colliders-published` and `door-approach-reachable` (all 47 front doors reach open ground). Found and fixed on the way: the dock's land was a 0.9 m plateau with no way up from the street (timber steps added at its back) and its raft-house gangplank stopped 1.4 m short of the raft (lengthened).
- Compound `size:'xl'` (106 x 76, budget 400k): two 41 x 35 great slots, so the longhouse and the big man's house share one yard (showcase row `Compound xl: two great halls`, six buildings, no rejections). Rejections now say why and which size would take the key. Standard and large output unchanged (per-site geometry hashes identical).
- Arena: 201.6k -> 124.7k triangles (stands 130.8k -> 66.8k with arena-local low-poly tyre stools/chairs/tables that keep the same random draws, so every colour is unchanged; cage chain links 168-tri spheres -> 12-tri boxes). Footprint 56 x 56 x 16.9, unchanged.

- Animation (`src/93-anim.js`, shaders in `src/22-mat.js`): culture awnings, banners and flags and `tarp()` sheets flutter (per-vertex `aFlut` weights written at build time, pinned edges 0, big sheets subdivided; about 10k extra triangles in the whole scene); glow pieces flicker (flames most, bulbs less) and the pool lights flicker with them; smoke rises from every `stovepipe()`, `fire()` and the smithy and fuel-generator stacks as one instanced draw call (about 400 puffs, never in a bbox). All a pure function of the animation time (`?t=` pins it).
- Night: windows follow an evening schedule (a sim clock: about 85% lit at dusk, a fifth by 02:00, a few early risers before dawn), each pane in its own hash-staggered order; the Time select sets the clock and the Clock button (or `?clock=N`) runs it. Light volumes: an additive cone under every lamp bulb (164 in the showcase) and a light spill out of every front door the schedule has lit (40), two draw calls.
- Long-range shimmer of containers and silos: anisotropy at the renderer's maximum (capped at 8) on every canvas map, and the tiling maps carry their own mip chains whose levels from 2 down fade toward the texture's mean colour (`softMips()` in `src/20-tex.js`), so ribbed sheet reads as its average tone at distance. Checked with a 200 m shot before and after.

- The arena is a hell-in-a-cell: roofed cage on the pit wall top, tyre-chair stands (about 200k triangles).
- 33 defs, 33 sites and 40 placed buildings in the showcase (the standard compound places 4, the large one 3), 1.08M triangles in the whole scene; `verify.py --assert` passes all eight checks under every culture pack.
- Culture system moved to `core/sockets/` (shared, with a runnable example); Republic is red, Voth blue, plus Yuni (yellow, hyperboloid) and Beast Riders (green, claw).
- Flora is placeholder-only (`plant()`, 349 slots in the showcase); banners stand off their poles; shop signs are pictographs (fish, shield, crossed swords, gear and wrench, crate and sack, bowl, anchor, ticket).
- QA passes on socket overlaps (emblems, windows, doors, panels), stairs meeting landings, floating parts, z-fighting, car walls, arena cage layers, the warehouse crane, the dock hoist wheel.
- `plane4` used the wrong corner (every sheet half a width off in x) and `spin()` polluted the footprint bbox: both fixed in `30-geo.js`.
- Bus and semi wheel axles, bulkhead trim bars off-centre: fixed in `32-cores.js`.
- Steel access (`stStairs`, `stLanding`, `stFloor`, `stRail` in `34-adds.js`): channel stringers, checker-plate treads, grating landings, pipe rails. Used by `lg-stack` (all flights and balconies), the tank-tower switchback landings, the bulkhead's side landings, the granary catwalk, and every `stairs(...,{steel:true})`. Timber builds keep `deck`/`stairs`.
- Compound `size:'large'` (82 x 76, best-fit slots, a 41 x 35 `great` slot): the showcase's large compound takes `lg-stack`, `warehouse` and `dw-silo` with no rejections. The default compound's geometry is unchanged (same hash).
- [ ] **Takes the material library** (materials.json, src/29y-pa-matlib.js): planks, earth, concrete, timber and cloth. The rusty metals
      (corr, cont) take metal.corrugated.rusty (2026-10-06, late: 85 % of its own rust colour; reads browner than the procedural orange).
      corrH (horizontal ribs), sheet, iron, steel, bottle and chain stay procedural. ?mat=proc shows the old look.

## Walking (core/walk)

- [x] The viewer is core/host's (2026-11-09; `src/99-host-take.js` replaced `src/92-camera.js`, and `src/91-pa-api.js` is the probe's fields, handed to the
      host's probe): the one key map's controls, the host's walker on `KWALK`, the cut-away of `core/engine/91i-interiors.js` (read by path for its units).
      E stays `35-pa-open.js`'s own listener (the bundles share that file), so the take binds E to nothing and the key map's Door button calls the same.
- [x] Every building's colliders (36-def.js `rec.coll`: oriented solids, floors, ramps) are core/walk records since 2026-11-09 (`paWalk` in
      `src/99-host-take.js`, through `KWALKBOX`), so the walker is stopped by walls and stands on decks without the interiors; KWALK is cleared and
      refilled at each world build (a culture rebuilds it).
- [x] The walk mode (F) stood on `KWALK` (`src/92-camera.js` `paMove`, now the host's walker): the interiors' floors, stairs, entry flights and walls that `KFURN` writes as each building is
      furnished (`cfg.walk`), over the terrain; up 0.7 m, no stepping off a deck's edge, a 0.3 m circle that slides round blocks. Checked headless: the 17 entry
      flights of the furnished buildings are all climbed.
- [x] Only buildings with an interiors set were in the registry (a solid shell, the yards, the walls were walked through): the colliders above cover them.

## Doors, glass and the dark voids (core/door, 2026-11-03)

The owner: "remove all dark voids and make all windows, doors and portals actual doors or windows that have transparency", doors that open and shut with a key or by an NPC, "real glass", every interior region reachable. The records are core/door's; the kit's drawing of them is `src/35-pa-open.js` (`poLeaf`, `poCard`; `wallOpen` records each opening it leaves).
- [x] Before: every `door()` call drew a painted leaf on the wall's face (the walls are solid: no opening behind a door); the longhouse's closed front had two black plates standing for its outer doorways, with a leaf drawn ajar before each; the shaman's hut doorway was a black plate behind its hide; the prisoner cells' barred slits and the cell door's wicket were black slots; the 317 panes were the kit's 0.78-opaque glass on solid faces (about half moved to `winlit`, an opaque teal pane by day), the lit ones an opaque glow plate.
- [x] After: 137 doors in KDOOR (every `door()` of the showcase, the longhouses' outer leaves and the cell door; ids `<def key>.<placement>.d<n>`, `longhouse.0.d3`). 12 are leaves that open and shut (E within reach, the "E: open the door" tip, one InstancedMesh): every `door()` drawn in an opening its wall left (the bulkhead's, the chief's, the farm shed's, the cages', the dock's), and the longhouse's three front bays, now real doorways cut through its wall (`patchWall` takes `holes`; its patches still draw their random numbers), the outer two leaves standing ajar as drawn and the middle one open a crack. 125 are LOCKED (a solid face, nothing behind it): a record each, the leaf as drawn; their walk blocks are switched off, since the shells are not in core/walk and the walker kept the way it had. Panes: 317, KGLASS 'frosted' (salvaged, scratched glass: light through, little view; the bottle-green tint per pane), the `winlit` ones glass by day too and opaque only while lit; 1 stands in a real opening, the rest before a room card (KGLASS 'room'), or before a glow card where the builder drew a lit window (`o.lit`: the lamp-lit room behind the glass). The black plates and slots are room cards. Every replaced colour still draws its `rr()`, so no building moves or changes colour.
- [x] The reachability audit (?interiors=1; `KWALK.reach` from each furnished building's front, the ground walkable, every door opened): 63 of 84 interior floors reached before, 63 of 84 after; the doors changed nothing.
- [ ] Unreached (21, before and after): the bottle cottage's floor (0.5 m up, no entry flight from the ground), the stilt house's perch, lg-stack's flat 2a, flat 3 and penthouse, the twin silo's two upper floors, the bulkhead's first, second and west terrace floors, every storey of the tank tower, the chief's throne room and tower floor, the farmhouse's silo, ground and upper floors, the watchtower's cab. The interiors kit's set plans these storeys (kits/interiors/sets/post-apoc.js) without the stairs or entry flights the builders drew (`stStairs`, `stairs` and ladders are colliders in `rec.coll`, not core/walk floors), so the walker meets no way up: register the builders' stairs and ladders in core/walk (36-def.js COLL already collects them), then rerun the audit.
- [ ] A locked door on a solid face is still a solid face: with ?interiors=1 the room behind it is furnished but seen only through no opening. Cutting the shells' walls behind their doors (as `wallOpen` does) would make those doors operable; the builders were not changed beyond the longhouse.
- [ ] An operable leaf is one plain painted box (the drawn leaf's inset panels and handle do not swing, so they are not drawn on it).


- [ ] (2026-11-09) **A guest on a page with no core/door host draws its leaves shut.** Iziz's `--kit` pages (Pylon's sheet)
      carry KDOOR but not `90-core-door-host.js` (Iziz hosts its own doors in 95j), and `35-pa-open.js`'s `poFlush` threw
      "KDOORHOST is not defined" at build there (the page drew nothing). It now skips `KDOORHOST.instanced`/`pose` when the
      page has no host: the Post-Apoc leaves on those pages stand shut and do not open. Hosting them needs Iziz's 95j to pose
      them, or the page to take the core host.

- [ ] (2026-12-07 sweep) **Merged arcology shells are drawn uncut at their planned doors** (Drum, Torus, every post-apoc host):
      the planner's `PO.opens` never reaches the merged per-material buckets. `src/91g-door-cut.js` (on
      `claude/asbuilt-arcologies-f98e9e`, not on `main`) cuts the shell at each door after `place()`, taken into every host
      through `apoc_bundle.GLUE_AFTER` (which `tools/kit_pack.py` includes there): Drum then had 1,834 of 1,894 doors cut and 60
      kept for cause. `tools/reach.py` under-reports what the bundle glue reaches (Hook, Screamers and Span grew about 12 KB each).
      The same fault can live wherever walls are merged by material before the doors are known: the `core/engine` kits
      (Scyvoi, nomads, Eternian, Islanders, Lizardmen, Yeti), the Zeijani and Noah's Regret forks, Locus's Yuni fork.
- [ ] (2026-12-07 sweep) **Uncut doors recorded as expected failures** on `claude/asbuilt-checks-d324df` (every one "no opening of
      the kit at it", the 91f hook): Drum 1,406 of 1,466 planned, Torus 690 of 715, Screamers 25 of 26. The counts predate 91g
      above; recount once both branches are in.
- [x] (2026-12-07 sweep) **`verify.py --assert` printed every assert PASS and "OK", then exited 1.** Closed 2026-12-08: with
      `--no-cache` it exits 0, and the exit 1 did not come back.
- [ ] (2026-12-08 sweep) **91g is on `main`** (98cfb3900, with the arcologies branch), and so are two build-time checks this kit's
      hosts publish: `storey-y` (`lgStoreyCheck`, `src/42-lg-dwell.js`) and Torus's `slabs-drawn`. **Drum's tank pods are partly
      fixed**: `src/40-dw-small.js` puts the pod floor at the record's height; 153 pieces and 29 floor findings remain. Other small
      dwellings whose record y and drawn floor come from separate constants may show the same. The rebuild also changed Hook,
      Screamers and Span, which `tools/reach.py` does not list (the `GLUE_AFTER` under-report, still open).
- [ ] (2026-12-07 sweep) **A change to `kits/interiors/sets/post-apoc.js` reaches 99 builds**: fix this kit's interiors in its
      own floor geometry (40-dw-small, 42-lg-dwell, as the arcologies session did) and run `tools/reach.py` before touching the set.
