# Ys — known issues
build.py prints every unticked item on each build. Claude: when Travis asks for changes to this world,
remind him of this list first. Tick `[x]` and date an item when it is fixed.

## Deliberate drift in vendored fragments (`build.py --vendor-check` reports these as "adapted")
- `71-port-terrain.js` also calls `ysGroundTint` (the karst's colours) when the city defines it (Oct 5 2026).
- `54-mat-concrete.js` (from `kits/ancients/src`, Oct 5 2026): `bodyGroup` passes `ysCutY(d)` to a standing body, so
  every tower that builds through it (D, E, F, H) is cut at a storey when the city names a height. One line.
- `71-port-terrain.js` (from `kits/port/src`): `portNatH` delegates to `YS_NAT` when the city target
  defines it, and the port's nature scatter is skipped in that case (the biome plants the ground). Two lines.
  Since 2026-10-13 the port's sea is core/water's (`71w-port-sea.js`, vendored byte-identical; the port's
  `portBuildTerrain` calls `portSea` instead of building its flat sheet): this copy takes the same change, so its
  drift from the port is still the lines above and no more.
- `52-sky-abc.js` (from `kits/ancients/src`): `ysCutY(d)` is the `y1` of a ruined (decay 1) body when
  `YS_CUT` is set, so a drowned host is cut at a datum instead of at the kit's own ruin height; `ysPodiumR`
  shrinks `skyPlinth` to `YS_CUT.podium` (apron and plinth decor dropped); `ysWallHole` adds the way-in pods'
  holes to the body's hole predicate (skin, lining, window cells and lobe bands all share it) on A, B and C.
  Three helpers at the top and seven one-line edits; the kit's intact and toppled paths are untouched.
- `58-sky-f.js` (from `kits/ancients/src`): besides the Oct 5 host hooks (every tray standing, the core to the ground, the
  way-in holes), a cut body draws a torn top over its last tray when `YS_CUT` is set (Oct 12 2026: the core and the next
  band's lining standing 2–12 m, ragged, a few mullions, a sagged wedge of the next tray). Hash noise only (`fbm`, the
  lathe's `jag`): the builder's stream is unchanged, and the kit's own paths are untouched.
- `8aj-alt-a-bole.js` (from `kits/ancients/src`, Oct 12 2026): the Bole as a host. `/* YS */` hooks, typeof-guarded like
  the Pierced Stack's: with `ysCutY(d)` every rib ends in a ragged stub a few metres over the cut, the core snaps 9 m over
  it, the trays stop at the cut (the last is the roof), no saucer stands or falls; `ysWallHole` cuts the way-in pods'
  holes through the drums; with `YS_CUT` set the ground disc, apron, rubble, moss, trees and figures are left out (under
  the sea). The kit's own paths are untouched.
- `92-camera.js` (from `settlements/iziz/src`): since 2026-10-15 both are on core/host (Iziz's keeps ui, uiButton, setView
  and Labels); Ys's keeps, beyond that, a preset's seventh (the hour), eighth (the compass) and ninth (Inside) elements,
  the inspector's words (ground and sea named), Inside, the Compass, regAt and the ray and canvas the city's editor uses,
  and the walker's floor on the sea (YS_WALK). `n` noon/night is a take key (99-start.js). Back-port the compass to the
  standard pack once Ys is on `main`.

- The Highlands kit (`70-hl-tex`, `71-hl-mat`, `71b-hl-motif`, `71c-hl-openings` since 2026-11-09, `72-hl-helpers`, `73-hl-carve`,
  `74-rep-dwell`, from `kits/highlands/src`, read in place since 2026-11-09) is RENAMED AT BUILD TIME (`VENDOR_SUBST` in
  build.py, applied to the body only): `HPAL` → `HLPAL` and `const hC=vC` dropped (Ys's `60-hyk-mat.js` declares both
  names, and 88b reads `HPAL`; the kit's hC is vC, exactly Ys's hC), `MAT.rock` → `MAT.hlRock` and `MAT.turf` →
  `MAT.hlTurf` (the kit overwrote core's `68-mat-v5` materials that `36-decor` and `64-houses-def` draw with). A
  new name clash upstream shows up as the build's duplicate-name error.

## Open
- [x] (2026-12-13) **Godot 4.7.2 native Krabi-lagoon build (`res://ys.tscn`, `native:ys` in Gallery/Home)**: sited at
  Scale Model `5.1` pin `siauw28o8v` (`px 788, 741`, local Ring Sea datum `0.0 m` = `-1500.2 m` planetary datum;
  `settlements/ys/tools/{export_ys_region,bake_ys_ground,bake_ys_city,export_ys_ruins_glb}.py`, `godot/ys/*.gd`,
  `godot/krator/{khyk_sdf.gd,khykkousoi.gd,hyk_lagoon_flora.gd,hyk_shell.gdshader,hyk_water_lagoon.gdshader}`). Opens a
  wide `~1,850 × 1,450 m` inner lagoon with 38 drowned + 6 landward `d = 1` (`YS_CUT`) ruined & barnacle-encrusted Ancient
  skyscrapers (`0` pristine white), 12 half-sunk un-podded Ancient civic ruins, 11 authentic original Hykkousoi landmarks
  (`ys-landmarks.glb`, `hykkousoi.glb`, `ys-hyk-extra.glb`, and `skyH_pharos` with seated `hyk_pharos_crown` at `cutY = 228`),
  809 climbing 3D barnacle colonies, 257 shaft-radius-seated SDF pods, 32 bone-rib spans, `nwbay` + `ringisles` + `k-guilin`
  3D flora/reef (`26,842` instances), and 6-layer foot/boat/gill-sump navigation (`godot/tests/ys_lagoon_test.gd`: 37/37 pass).
  *Note on `tools/kit_pack.py`:* `_seal_vernacular` (`hyk: True`) omits `core/rand/08-core-rand.js`, skipping 7 `KRAND`-using
  pieces (`hyk_pearlmongers_guild`, `hyk_house_rich_1..3`, `hyk_shop_pearl`, `hyk_shrine_tides`, `hyk_shrine_seagods`);
  `export_ys_ruins_glb.py --extra-hyk` exports them to `godot/data/kits/ys-hyk-extra.glb` without touching `kit_pack.py`.
- [x] (2026-11-10) **The city page threw in the biome** (`BIO.phaseAnimMat is not a function` in nwbay's fauna): Ys read nwbay
  in place with only four of core/biome's fragments (10, 20, 30, 40), and the bay's fauna calls 35's `phaseAnimMat`, so the biome
  never built (858 of 2219 volumes empty, 891 untagged: prism gum and the rest). It predates the chain's read in place (the
  page of 2d530d40 has the same call and no definition). `BIO_INPLACE` now takes the five nwbay's own build lists between 30
  and 40 (31j, 32, 33, 34, 35). And the `voth-trades` check lost `port_order_chapterhouse` when src/ dropped its copy of
  Iziz's chapterhouse: `tools/check_trades.py` `EXTRA_SRC` names the dirs Ys reads in place, and `verify.py` passes them.
  `verify.py dist/ys.html --assert` on SwiftShader: error panel clean, OK, 54 pass, 2474 volumes, all tagged; `kit.html` and `mock.html` OK, 24
  pass each.
- [x] (2026-11-03) **The biome is read in place** under the names `src/86-bio-*` had: `core/biome` (10, 20, 30, 40) and
      `biomes/nwbay/src` (species, trees, variants, floor, dress, assembly, fauna), the city target only; src/ keeps no copy.
      The leaves were identical to the kit's but its fauna, which predated `BIO.dynamic` (the flocks and pods registered, exported
      and their motion baked), and the core was behind. `verify.py --assert` on the city page before the change: 42 pass, none
      fail (the Overview screenshot timed out on a loaded machine); after it: to be rerun (the page did not finish loading in
      five minutes while two other verifies ran). The page itself builds and its syntax checks.
- [x] (2026-10-15) Ys on core/host (ROADMAP.md section 10, step 5; core/host/README.md), all three pages (the city, the kit
      sheet, the mock): host.FULL without core/space (the vendored biome core's scatter takes its grid when the module is
      on the page) and without core/edits (the city's editor is its own). The camera, the controls, the walk (F; on the
      sea the feet on the surface), the frame loop, the panel, the probe's frame, the inspector (I hover, a click: the
      words 92-camera.js gives, the ground and the open sea named), marks (P, they replace the polygon tool), the minimap
      (M) and the cutaway (X: every building with rooms, its storeys the rooms' floors; 1256 units in the city, 83 on the
      kit sheet) are core/host's; `src/99-start.js` is the take, FRAME_HOOKS before the camera as before. REG is read into
      core/tags by `src/91t-ys-tags.js` (city 2435 records, kit 98, mock 5; 0 unknowns, no building without a culture or
      types). The city's editor takes a click while it is open (o.click) and lets go of the camera's Q / E (its keydown
      now registers in KHOST.onTake). The compass rose moved left of the stats panel. Proof: verify.py --assert unchanged
      on the three pages (every invariant as before; triangles and draw calls equal to the baseline: city 29,488,786 / 186,
      kit 4,260,836 / 99, mock 561,096 / 58); a scene census at four views of each matches the old pages exactly (each old
      page matches itself run to run too); hostcheck, the cutaway, the sea walk, the sea's name and the editor's click and
      keys exercised headless on the city.
- [ ] (2026-10-15) The city editor's live buildings are not core/tags records (91t-ys-tags.js reads REG once, before the
      take): the host's inspector and minimap do not see a building placed live, and a deleted one keeps its record.
- [x] (Travis, Oct 5 2026) **Infill the empty spaces in the central region**: the open ground between the inner quarter's
      blocks, the strip and the shore still has gaps where nothing stands (the lanes' quarters that refused a villa, the
      edges of the land blocks toward the water). A pass with the small pool, as the strip's ring houses are placed.
      *Done (Oct 12 2026):* section 6 of the placer, `YS_CENTRAL` (NOTES.md "Travis's three open items"); 181 small
      buildings, three candidates in ten kept as 16 m yards. Open: see "The central infill" below.
- [x] (Travis, Oct 5 2026) **Every Sky F must be the stump-plus-pods version**: a Trays tower drawn whole or without pods
      (the tall pool's cut at 178–250 m reads as a whole tower; a stump whose pods failed) is wrong; cut them lower and
      make sure each carries pods on its trays. *Done (Oct 12 2026):* cuts 118–154 (tall) and lower, a torn top over the
      last tray, four more pods each, one to a tray's crest (`trays-are-podded-stumps`).
- [x] (Travis, Oct 5 2026) **More ruined buildings in the drowned area**: beyond the three civic ruins in the east polygon,
      the drowned grid between the stumps wants more fully-ruined, un-podded Ancient kit buildings (the hospital, the hotel,
      the bunker, the smaller civic pieces) standing on the bed with their lower floors under water. *Done (Oct 12 2026):*
      `88-city-sunk.js`, eight more (the Redoubt, the Terraces, the Linked Blocks for the hospital, five Watch Cups;
      `ruins-in-the-drowned-grid`). Open: see "The sunk ruins" below.
- [ ] (Oct 12 2026) **The central infill** faces each house to the nearest street along the grid, so a house in a quarter's
      middle can face a street 30–50 m off across its neighbours' backs (its 3 m dooryard is kept clear, nothing more);
      there are no paths to the infill's doors and no courts: a courtyard ring (`ysPlFront` `inward`) per quarter would read
      as planned. The yards are left to chance, not laid out. Its 2.85 M triangles put the city at about 27.4 M of 30 M.
      *Oct 12: a house with no street within 24 m fronts the nearest yard within 30 m, so a quarter's middle builds small
      courts; still no paths to the doors.*
- [ ] (Oct 12 2026) **The sunk ruins** keep their standing mass (`YS_RUIN_TYPES[].core`, measured off the builders at decay 1)
      6 m clear of everything and 10 m clear of every span's line, but their aprons, berms and forecourts lie on the bed
      under 15–29 m of water and may pass under a host's cap (not its body at 80 %). The kit's Cloister (the hospital Travis
      named), the Bastion Drum and the Assembly found no gap clear of the hosts, the spans and the harbours' water (refused,
      `PLACE.refused`); the Linked Blocks stands for the hospital. The Vault is not tried. They stand round the grid's edges
      and in its north (the Linked Blocks and the Watch Cups among the stumps there, the Terraces by the Needle, the Redoubt
      south of the Pharos): the grid's middle between the Amphitriton's neighbours has no gap their standing mass fits.
      Not podded, no door marks, as in the east. Which of two types that fit the same gap gets it is the list's order.
- [ ] (Oct 12 2026) **The biome re-vendored** after the nwbay fruit pass: the trees are variants now (`86-bio-56-biome-nwbay-
      variants.js`: each species grown six ways once, every tree an instance of one). Their bark as instanced items cost
      120 draw calls, so Ys sets `BIO.host.bakeBark` (an option added upstream, default off) after binding: the bark is
      baked per material as before. Set after `BIO.init` because it keeps only the host keys it knows. The kit's new
      Madagascarene zones (`tsingy`, `hollow`) read zero here: Ys's karst is towers, not blades, so they stay unbound.
- [x] (Oct 12 2026) **The Bole** is still not a host: six twisted ribs carrying trays, no wall for a pod to root in; a host
      spec needs a way for a pod to grip a rib (a saddle on the rib, or pods only on the trays), a design call.
      *Done Oct 12: pods only on the trays (`HOSTSPEC_BOLE`): a pod stands on a tray's deck and roots in the glazed drum of
      the tray above, at one of six crests midway between the ribs. One stands, by hand, in the outer bay ("The Bole
      stump", cut at 186 m: 10 pods on five trays); it is in no random pool, so no other host moved.*
- [ ] Phase 0 terrain is the port's tensor grid sized for a coast along x: 10 m cells only within ~900 m of the
      origin, 90 m cells beyond. Phase 3 replaces it with the Ys terrain mesh (regular cells over the 3.2 km map,
      a far-country mesh for the volcano and the Inner Wall).
      *Oct 12: the river shows it: its flat sheet meets the 10 m triangles in a saw-tooth waterline (the banks' easing
      in `ysRiverY` smooths the slope, not the cells).*
- [x] (Oct 5 2026) No nature scatter on the natural ground until the NW-bay biome is bound (phase 3). Bound: `biomes/nwbay`
      vendored as `src/86-bio-*.js`, the host binding in `targets/city/86-bio-45-city-init.js` and `89-city-biome.js`
      (NOTES.md "The biome bound", API.md "The biome").
- [x] The foreign quarter's buildings (Iziz, Republic, Voth, the chapterhouse) carry no ROOM records until
      their own kits register them (DESIGN §7). Built since Oct 5 2026 (88c-city-foreign.js): door marks only, the
      Highlands houses' and the embassy's estimated at the middle of the front (their helpers record no door).
      *Oct 12: every foreign residence has a room with its bed, store and food spots (88c ysFqRoom, from the builder's
      main body; estimated, `est:true`). Still open: the trade buildings (shops, tavern, workshops, warehouse, market),
      the embassy and the chapterhouse have no rooms.* *Oct 12, later: they have them (`YS_FQ_ROOMS`, read off the
      builders' constants: the shop units, the tavern hall and its three inn rooms, the workshops, the smithy, the market's
      stalls, the warehouse and its office, the embassy's hall, envoy's chamber, tower study, kitchen and domed hall, the
      chapterhouse's reading hall, archive and scriptorium; 37 rooms in 14 buildings, `foreign-trade-rooms`). Estimated, not
      read off partitions.*
- [ ] The Ancients hosts get door marks only at their accreted landings (DESIGN §7).
- [x] (Oct 5 2026) The ground painter was the port's (red soil in patches, dry grass). Re-keyed to the bay's jungle floor
      (`ysGroundLush`, 84-city-geo.js); the farms' soil paint is softened half-way to it. The city's land blocks read as
      lawn: no worn paths or dust round the houses yet. *Still open after the bind (Oct 5 2026):* the biome's floor
      (ferns, grass, moss, logs) covers the port's paint near the spine; beyond the floor's LOD bands (1.25 km) the red
      soil shows between the impostor trees. The painter should read the biome's zones (`NWBAY.zones`) the way the
      nwbay ideal type paints by zone (its 45-host-stage: litter, rainforest litter, tawny slope, beach, crust).
- [ ] The nacre material fades underwater only through its own hook (`hkNacreHook` calls `portUWsh` first);
      any new shell material with an `onBeforeCompile` must do the same or it will glow under the sea.
- [ ] The sea plane shows moiré at the mockup's low grazing presets (the port's sea at a 10 m tensor cell);
      revisit with the Ys terrain mesh in phase 3. 2026-10-13: the sea is core/water's CDLOD mesh now (the port's
      `71w-port-sea.js`), not the tensor-cell sheet; not yet looked at in the mock's grazing presets.
- [ ] Nothing rides the sea. It is core/water's open water since 2026-10-13 (`WATER.heightAt`, `WATER.ride`), with the
      port's calm share of the wave field (at most 14 cm): the moles' boats, the ferries and the pontoons are baked or
      fixed, so they keep their waterlines rather than ride it.
- [ ] `ysHostMembers` mirrors the kit's strut and leg constants for Skyscrapers A and B (positions, counts,
      which are gone when ruined). Re-read `kits/ancients/src/52-sky-abc.js` whenever the kit is re-vendored,
      and add C, D–K as hosts of those kinds are placed.
      *Re-read Oct 5 2026* at the re-vendor (the RESTAND: A's strut feet at r 60, B's legs raked from r 42 to the lobe
      tips); the caps came in to 66 (A) and 56 (B).
- [x] (Oct 1 2026) The rich pod's door lamp floated beside the lip: a pearl on nothing. Lamps take a `bracket` anchor
      on the shell now, and the accreted pod's lamp sits on its own surface beside the door.
- [x] (Oct 1 2026) The drips under an accreted pod did not meet the shell (an approximate underside). They are read
      off the superellipsoid itself and bedded .22 m into it.
- [ ] A strut's shaft is modelled as a capsule (r 2.75) though the kit draws a 5.5 x 4 beam: a runner rooted on a
      shaft lands up to .65 m proud of or inside the beam's corners. Heads are boxes and land exactly.
- [x] The kit's towers have no stairs between their floor plates (`kits/ancients/KNOWN_ISSUES.md`, "Found by
      Ys"): from a way-in pod only its own plate is reachable on foot. Grow Hykkousoi stairs inside the hosts
      in phase 3, or re-vendor the kit once it has stairs.
      *Done Oct 12: newel stairs in the lift core link every inhabited floor of a host to the next (88a FLOORS.stairs,
      drawn by 88b; `host-floors-linked-by-stairs`). The kit's slabs are not holed for them: the stair meets the ceiling
      inside the closed core.*
- [ ] A way-in hole is cut on the lathe's quad grid (A: 2.2 m columns, 0.5 m rows at the mock's cut), so its
      edge is ragged by up to half a quad; the pod's fillet (reach 1.35 R) hides it from outside, but from
      inside the host the lining's hole (nu 80) is coarser than the pod's back and shows a notch or two.
- [ ] In the mock the L1 datum on Skyscraper A falls on its base cone, which has no plates: the L1 pods there
      are dwellings with landings only, not ways in. The city places way-in pods on plates only.
- [ ] The accreted pods' room polygons are circles of 12 sides; a bed against the wall can still clip the
      shell by a few centimetres where the lathe noise pulls the wall inward. The interior pass should read the
      wall from the pod's `inner` surface rather than the nominal radius.
- [x] (Oct 1 2026) `hykPad` inside a builder: its geometry went through the frame but its deck record did not, and
      `HYK.placeOn`'s `o.landing` converted to world first, so a grown pod's landing stood at twice its coordinates
      (agents B, C, D). It draws in the current frame and records world now; `hykBridge` and the pontoon likewise.
- [x] (Oct 1 2026) Doors blocked by the building's own skin (Travis: the barracks). 90 of 210 doors on the kit sheet
      showed a wall through their lip: the base fillets, skirts and second skins were never holed. Every HYK building
      now clears its own geometry out of each door's passage when it is done (`hykCutDoorways`, 62); 206 doors are
      clear. Of the four a ray still meets: the Treasury's swung-open seal leaf, the quay's edge and the Amphitriton's
      shrine-niche step are by design; the hanging tavern's store door faces along the host and the host's skin
      stands in its passage (agent C's layout: turn the door, or move the store pod off the face).
- [x] (Oct 1 2026) The Amphitriton's vault let the rain in (Travis): the petals part where they taper and the spire
      is an open lathe. A webbing shell under the petal edges, holed at the L2 doors, and a crown disc close it.
- [x] `hykLatheAt` reads the bare profile, so on a lobed, fluted or ringed lathe its point is off the skin (up to the
      lobe amplitude: 0.85 m on the Citadel's wall) and a lip floats or sinks. Agents A, E and G each wrote a corrected
      copy (`hykHouseLatheAt`, `hykTideAt`, the `hykMil…` radius); the Citadel uses `hykTideAt`. Fix it in 61 and
      retire the copies (the callers that scale its result themselves must stop).
      *Done Oct 12: 61's hykLatheR is the one modulated radius (the lathe draws with it) and hykLatheAt reads it; the
      housing's, the Tides', the military's and the shops' copies are retired.*
- [ ] `hykStairSpiral` takes the host's world centre and `rAt`, so inside a builder it must be called with the frame
      stood down (70's `hykHouseWorld`); give it the frame treatment `hykPad` got.
- [ ] The kit sheet's generated `— front` and `— eye level` presets for a landmark (the Amphitriton, the Citadel, the
      Inn) stand in or behind the neighbouring rows; judge those from the row preset or a `--cam`.
- [ ] The merge look-round was at row and host scale (every row, every host from both sides, the Citadel close);
      the agents' own close looks (eye level, inside) died with them and were not redone piece by piece.
- [ ] The Citadel: its bridge head at the west waits for the span to the Amphitriton (P3); its terraces are 1.6 m
      steps with flights on two bearings only (no seat steps); the towers have no way in; the Treasury's place in
      the precinct is the city's to choose. The gate hole is cut on the wall's quad grid and its inside edge is ragged.
- [ ] The dyer's cloth hangs as flat panels on a rail; from a distance the door's lip through them reads as a sign.
- [ ] The view select does not follow a preset chosen by the harness or by `_api.setView` (cosmetic; the port
      behaves the same).
- [x] The furniture set's bowls, basins and the hearth have no inner skin (drawn before `F.lathe` took `flip`): a
      `dark` fill a finger under the rim stands in for the hollow. Re-draw each as two lathes, the inner one flipped.
      *Done Oct 12: an empty dish is a real hollow (the profile cut at the rim, a flipped inner wall to a floor above its
      stem); a filled one (the hearth's ash) keeps its contents' surface.*
- [ ] The kit sheet draws variant 0 of every furniture piece, so the shell stool's barnacle variant is never seen.
- [x] The weed (cloth) material carries the weed map's green cast: coral cloth goes to mud. A neutral cloth map would
      let `F.pick('coral')` read true on cushions and slings.
      *Done Oct 12: the furniture's cloth is a pair of its own, hkCloth, on the library's seaweed weave (materials.json,
      tex/), neutral, so the vertex colour reads true; the weed pair keeps the kelp card.*
- [ ] The karst stacks are a heightfield: no overhangs, undercut bases or sea notches (Krabi's towers have all three);
      `core/terrain`'s carve patches are the way to them. The crowns are domed now, painted jungle; *the jungle is bound
      (Oct 5 2026)*: cliff figs with root curtains at the rims, the karst forest on the tops, the hanging gardens on the
      faces (89-city-biome.js); the overhangs and notches are still the open part.
- [x] (Oct 5 2026) **Every drowned host was Skyscraper A.** The chain is re-vendored and the hosts are A, D (the
      Monolith) and H (the Warden), D and H standing on the bed with pods on their faces; the awash blocks carry short
      Wardens and Monoliths. Still open: the Pierced Stack and the Bole (the alternates' helpers and kdefs in
      `8aj-alt-a-bole.js`, and their own cut and breach in place of `bodyGroup`'s), and the 4 land-quarter plots
      (`PLACE.slots`, kind `land host`) that wait on the mid-rise types.
- [ ] (Oct 5 2026) The land quarter's reclaimed Ancients are Warden and Monolith stumps (decay 3), not the apartments and
      offices DESIGN §5 names: those builders draw several variants in one call and need splitting first. *The apartments
      and offices are done (Oct 5, `69j-host-offices.js`: the Apartments, Office B and Office C stand reclaimed on land;
      noted Oct 12).* Still open: the port's salvage dressing is not applied to any host (`portRepair` does not handle a
      rotated group).
- [ ] (Oct 5 2026) A `//` comment inside a one-line vendored function swallows the rest of the line (it cost the city a
      leaked transform this round). Mark Ys hooks in vendored fragments with `/* */` only.
- [x] (Oct 5 2026) The Capsule Stalks' sockets are not used: pods take the centre stalk's smooth band only (one plate,
      so one pod). Growing into a socket needs `HYK.placeOn` to frame a pod on an off-axis core (a socket's position and
      normal are in `HOSTSPEC_STALKS.sockets(d)`; drop the ones above the cut). *Done the same day (NOTES.md "Pods in the
      sockets"); ticked Oct 12. The current city draws no Stalks host (the low and land pools' picks fell elsewhere), so
      the sockets show on the kit sheet only.*
- [x] (Oct 5 2026) The Arcades' sandstone and the Bell Hall's travertine were the board-formed concrete map, tinted. Done: the
      library has `stone.sandstone.ashlar` and `stone.travertine`, wired here (see "The library on Ys" below; noted 2026-10-06).
- [ ] (Oct 5 2026) D and H have no `ysHostMembers` (no struts or legs to reach for): the bridge graph's runners will need
      their faces and ledges instead.
- [x] (Oct 5 2026) The spans are not placed. The bridge graph (`88-city-spans.js`) joins every pair of neighbouring
      drowned hosts pod to pod, and the Amphitriton to land through the Tides mole: 8 spans, NAV L1 35 cells, L2 31.
- [x] (Oct 5 2026) The bridge graph's gaps: no piers, no link to land but the Amphitriton chain, the Citadel's span and
      the lily pads and pontoons unplaced. Now: piers under every bridge over 55 m, a spanning tree that puts every
      node (host, walled mole, the Citadel, the Winds) on a foot path to the shore, two towers bridged straight to it.
- [ ] (Oct 5 2026) The bridge graph's remaining gaps: the ladder is unplaced (above); the spiral stairs are showcases
      down a few shafts' faces to a wet landing, not links of the network (a stair down a stack is the next one); the Wet
      Cells stay an island reached by water (DESIGN); a landmark's span lands on the Winds' stack top beside the temple
      and on the Citadel's bridge-head pad (the pad `NAV_EXTRA` names 'Citadel bridge head'; without it the record's
      estimate at the stack's edge is used); the pontoon's flights at each end stand on the mole's plate edge.
      *Oct 12: the bone ladder stands on the moles' quay walls (every 55 m of edge, from under the water to the quay), so
      the kit audit has no def waiting; the stairs down the stacks and the Wet Cells' island are still as described.*
- [x] (Oct 5 2026) The roads are ribbons 22–30 cm over the heightfield (its 10 m cells made the vertex paint read as a
      zig-zag): on a hollow between two grid lines the ribbon can float by that much; the canal streets under the water
      are still not drawn. The lanes' ribbons stop at the streets' edges; no kerbs, no crossings.
      *Done Oct 12: the ribbons lie 8-16 cm over the drawn terrain mesh (ysMeshH: the tensor grid triangulated as the mesh
      is), sampled every 2.5 m; the canal streets are drawn on the bed, weed-dark, broken under hosts, ruins and moles.
      Still no kerbs or crossings.*
- [x] (Oct 5 2026) The foreign quarter is 60 reserved plots and the chapterhouse's square, with their swap lists; none
      of the foreign sets is vendored, so the quarter reads empty. The caravanserai stands on its nearest block. *Built
      (Oct 5 2026, phase 3): the Iziz Vernacular, the Republican dwellings, the Voth embassy and three Voth townhouses, the
      Historians' chapterhouse, in every slot (NOTES.md "The foreign quarter").* Open after the build:
- [x] (Oct 5 2026) The foreign plots (`PL_FOREIGN` in 88) were sized before the sets were vendored and do not match the
      kits' footprints: of the Republican set only the log izba (13 x 14, turned), the two-room log house (14 x 9) and the
      Saxon townhouse (9 x 13) fit the 13 x 11 / 15 x 12 / 18 x 10 plots whole, so 88c also admits a builder at scale .92
      or .86, and none of the Republican trade (75-rep-trade, not vendored) fits at all; of the Iziz set the shop row,
      the tavern and the rich houses never fit. Resize the plots per culture from the kits' `VERN.defs` w x d (Republic:
      15 x 15, 20 x 14, 10 x 14; Iziz: 19 x 13 for the shop row) when 88 is next open.
      *Done Oct 12: a plot is sized to the builder it wishes for (88 PL_FOREIGN pools by culture and wealth,
      ysPlForeignPick) and 88c stands that one whole: 153 plots, none scaled or turned.*
- [ ] (Oct 5 2026) The Highlands kit's furniture is placed from the master catalog (`FURNISH`, 89y-hl-furnish.js, not
      vendored): 88c stubs it, so the Republican houses stand without their barrels, woodpiles, racks and sacks, and the
      kit's 73b-hl-frame (the Fachwerk frames and the harlequin roofs) is left out, since its overrides of `vnWin`,
      `vnGableRoof` and `vnHipRoof` would redraw the Iziz houses too. The Voth townhouses are new builders in the embassy's
      idiom (77-voth-townhouses.js): Voth's own house builders are not on the Ancients lineage and were not ported.
- [x] (Oct 5 2026) The Voth embassy and the Historians' chapterhouse stand behind a lane of a Voth and a Republic block,
      facing the lane, where nothing had to be cleared: 88 never reserved the chapterhouse's 44 m square (the lanes cross
      the block's centre) and no plot takes a 36 x 34 compound. Neither has a square of its own, and the embassy's gate
      looks at the backs of the lane's small Hykkousoi houses.
      *Done Oct 12: both are compounds reserved by the placer (ysPlCompound) in the first block of their culture with no
      host, each with a paved square 52 x 42 m before its gate and an approach to the street. The Republic's first block
      holds the Trays stump at the head, which is why the chapterhouse's square never fitted.*
- [x] (Oct 5 2026) The moles were fill stamps with soft edges, no quay walls, and everything on them stood on the fill's
      own height (Travis: the military harbour z-fought at a distance). Now the fill lies 30 cm under the datum (inset
      7 m, sharp, under a walled mole), a plate at the datum less 12 cm covers the polygon, and a shell quay wall runs
      down to the bed round every edge of the big moles (the aprons keep their soft beach side, with the plate).
- [ ] (Oct 5 2026) The moles' quay walls are plain (coping, batter, the tide crust): no bollards, rings, stairs or
      ladders down to the water yet, and a mole's plate is one flat colour (the ground library's terrazzo is for it).
      The home-grown moles are organic and terraced now; the harbour moles (the military harbour, the headland, the
      Tides, the Library) are still rectangles. An upper terrace is lightly built (a few small houses) and its middle
      is bare; the flight between terraces has no landing at the top.
      *Oct 12: a shell bollard every 16 m along every walled mole's edge and a bone ladder down the face every 55 m (267
      and 56). Still open: stairs down to the water, the plate's single colour, the bare upper terraces and the flight's
      missing top landing.*
- [x] (Oct 5 2026) The Citadel's cliff stair hugs the analytic karst wall; the heightfield's 10 m facets put the mesh wall
      up to a few metres off it, so the stair floats a little in places and its brackets root in air or stone by chance.
      Its walkway north lands on the home-grown mole's quay edge; the Winds' stack has no stair yet.
      *Done Oct 12: its face radius is marched off the drawn mesh at each tread's height and bearing (ysMeshH), .6 m out
      from where the drawn wall falls below the tread.*
- [x] (Oct 5 2026) The Citadel stack carried the arena model under the Citadel's name. Now `hyk_citadel` is the
      new Archon's Citadel (74b: a swept ridge-backed mass with a honeycomb of oval windows, a great pointed arch over
      the audience hall, verdigris spires and dome, a crescent colonnade and a reflecting pool, the west bastion with the
      bridge door and the bridge-head pad) and the old model is `hyk_arena` (74b2) on the nearest land block with room
      for it, its ground levelled, ringed with the market's shops. The landmark stacks are fitted: the Citadel's an ellipse 56 × 84 m (its
      axis away from the bridge door, the Treasury on that side), the Winds' 54 × 57 m, both near flat on top.
- [x] (Oct 5 2026) The new Citadel's verdigris was sea-green vertex colour on shell: its spires and dome are the `hkVerd`
      pair now, the library's `metal.bronze.verdigris` (riveted panels: the rivets read at the spires' scale, a
      plain-patina variant would suit them better). The gold is still a warm hex on nacre.
- [ ] (Oct 5 2026) The Citadel's oval windows have bone-tube surrounds and a pane, not `hykWin`'s lip (the lip instance
      per window was a third of the budget); a window near a wing's ridge can show a sliver of the back face through
      its reveal. The Arena's pod room is still named the tribune.
- [ ] (Oct 5 2026) The library on Ys, first pass: the terrain keeps its procedural map (the karst limestone tiled over
      the flat read as vertical stripes: a wall set; a ground needs a slope-and-karst blend); the jungle canopy set is processed but unused (a slope-and-karst blend
      of limestone and canopy wants a two-map hook); the seaweed weave (`cloth.seaweed`) is unused (the awnings are the
      Iziz vernacular's `MAT.cloth`, not a hyk material); the Ancient towers' concrete (`MAT.white`, `MAT.rust`) keeps the
      procedural panel maps (no prompt for them yet); the sandstone and travertine repeat 1:1 over the towers' own UVs
      (a tile is a bay, about 20 m, so the ashlar's blocks read 3 m). The karst dressing is quads with no wind, no
      lighting trick for the cards' backs, and the vines hang 2.6 m off the analytic wall (the mesh wall can be a few
      metres off it). The kit sheet and the mock take the same pack (their pages grew 4 MB).
- [x] (Oct 5 2026) The restand plinths are gone from every host (`YS_CUT.noPlinth` always: Travis; the Facet's apron
      overrode a street). The hosts' record caps still measure the old podium, so a host reserves more ground than it
      covers. The Conocylinder takes no stair (its body skin runs down to the strut ring where the record says core),
      and the bone ladder (11 m, water to the L1 datum) still has no place: every host's deck at that height is its ring.
- [x] (Oct 5 2026) The city stood at 11.85 M of a 12 M budget with its densities cut to fit. The budget is 30 M for now
      (Travis) and the city's span two-thirds; the densities are back and the city is 8.5 M.
- [ ] (Oct 5 2026) `shoreAt` (84b) chooses the water side from ±9 m and flips on a flat beach (the fishing docks); the
      shore run decides it from ±40 m itself. Fix it at the source before anything else squares itself to a loop.
- [ ] (Oct 5 2026) The Urchin pod (`hyk_pod_rich_1`) placed without a way puts its store in its door swing; the city
      only ever places it as a way in (the sheet's case).
- [x] (Travis, Oct 2 2026) **The Archon's Citadel reads as an arena, not a citadel** (`74b-hyk-citadel.js`, the
      terraced arena-fortress on its stack). Keep the model as the city's arena with small tweaks (its name, a games
      floor, the tiers as they are) and build the Citadel proper as a fortress when the city is placed. *Done Oct 5 2026:
      the old model is `hyk_arena` (74b2) on a land block, the new Citadel is 74b (see the entry above); ticked Oct 12.*
- [ ] (Travis, Oct 2 2026) **Walkways and pads round a host must clear its exterior geometry.** On the Scallop Stack
      (Skyscraper B) the sheet's walkway ring runs through the stack's lobes: its radius comes from the host's capsule
      radius, not from its outermost skin at that height. Take the clearance from the host's real silhouette
      (`ysHostMembers`, `hostEdge`) at the walkway's level, with the same margin the runners keep.
- [x] (Travis, Oct 2 2026) **Host choice: prefer towers with little exterior geometry.** Not Skyscrapers B, F, I or J,
      and none of the new arcology types except the Pierced Stack and the Bole: lobes, fins and struts fight every pod,
      pad and runner. The P3 host list follows this (PLAN.md P3). *Superseded Oct 5 2026 by Travis's density batch, which
      brought B, C, E, K, F and the arcology types in as hosts (NOTES.md "Eight more Ancients as hosts"); ticked Oct 12.*

- [x] (Oct 5 2026) Rust: the Ancients in the water were rust-stained by tint only (`MAT.concreteR`). Fixed 2026-10-14: the
      ruined concrete takes `concrete.rust.streaked.sea` and the rust (`MAT.rust`, `MAT.pipeRust`) `metal.rust.heavy`
      (materials.json; 79z gives pipeRust world UVs). The vendored Arcades' sandstone and Bell Hall's travertine keep theirs.
- [ ] (Oct 5 2026) The harbour piers face straight out from their mole's edge; none is angled for the tide, and the
      shore run's piers keep their old spacing. The round warehouse's cart doors face wherever the mole's frame
      points, not the quay.
- [x] (Oct 5 2026) The river's pool sheets were flat ribbons at each pool's lip height and did not meet on the bends
      (Travis: discontinuous). One strip now, 62 % of the valley's width at bed + 55 % of the rise. Still no cascade at
      a lip: the strip steps where the bed does. The band's half-sunk hosts are all Arcades this seed (the low pool picks per cell).
- [x] (Oct 5 2026) The foreign slots' stand-ins are Hykkousoi houses of the middle pool (Travis: density); when the
      Iziz, Republic and Voth sets land, the slot's `standIn` record is the one to drop. The industry blocks' lanes carry
      small warehouses, smithies and poor houses (`PL_INDUSTRY_SMALL`). *Dropped (Oct 5 2026): 88c splices every filled
      slot's stand-in out of `PLACE.blds` at load and frees its box; a slot nothing fits would keep its stand-in (none this
      seed).*
- [ ] (Oct 5 2026) The sunk office terraces stand whole 100 m (east) and 116 m (north) above the water: the ocean's tallest
      ruins after the three full towers; their rust is the concrete tint only (`MAT.concreteR`, see above).
- [ ] (Oct 5 2026) The Comb (`altOfficeC`) is a flat bar in a radial host model: its back wall is 7 m from the axis at the
      middle, so a pod's satellites sit 40° round and one may land on a horn's end; the lived floors draw a small corridor
      ring in it. Office B's lobe bands are mostly holes at decay 3 anyway. The Apartments keep tray 6 (the kit drops it in
      ruin: it would float over the stem).
- [ ] (Oct 5 2026) The ruins in the east shallows: the polygon takes only the ruins that fit it with their footprint
      clear (the Vault, 390 m, and the Assembly, 210 × 260, never fit); a ruin's registry volumes are the kit's (`cls:'ruin'`),
      with no door marks. *Merged with the hosts' meshes since Oct 12 2026 (`ysMergeHostMeshes`); the kit's figures are no
      longer drawn on a ruin's drowned forecourt.*
- [x] (Oct 5 2026) The river's strip rides 35 cm over the terrain mesh wherever the heightfield has not carved the valley
      to the bed (the valley is missing over much of the farmland, e.g. at (-300, 330), and the cells are 90 m past 900 m
      from the origin): there the water lies on the grass as a sheet, not in a valley. The carve (`ysRiverY`) and the
      heightfield's sampling of it are the thing to look at. Before this round no strip was drawn at all: the loop broke
      at the first sample under the sea, at the mouth.
      *Done Oct 12: the banks are steep by the channel (70 % of the depth within .6 widths, 84 ysRiverY) and the strip is
      .95 widths wide, its edges buried in them, laid 25 cm over the drawn mesh at its own sample and its neighbours (not
      three either side).*
- [x] (Oct 5 2026) The Trays (`skyF`): a pod that is not a way in is centred on its plate, so its lower half sinks into the
      tray slab and shows as a bump under the tray, and its lily pad lies inside the slab; bearings are the crests of the
      middle band, and the lobes turn .14 rad a storey, so a pod far from the stump's middle sits up to .6 rad off a crest.
      *The bearings are fixed (Oct 12 2026): each pod stands on a crest of its own tray (`T.crest`, one pod to a crest); the
      sinking into the slab is still open.*
      *Oct 12: on a Trays (`host.shelf`) HYK.placeOn drops the kit items a pod puts more than .35 m under its floor, so no
      drip pokes out under the tray; the pod's body and its landing stay inside the 2.6 m slab.*
- [ ] (Oct 5 2026) The Pharos's mast is a plain nacre pole, 50–60 m from the crown's finial to over the Warden's spire; it
      wants stays or a cage. The beam's cone still clips the spire's finial when the crown stands on the spire's own side.
      *Oct 12: three stays run from the mast's upper collar to the crown's shoulders, knuckled where they root. The beam's
      cone still clips the spire's finial on the spire's own side.*
- [x] (Oct 5 2026) The Wet Cells' rock read pale on the barnacle set. Travis's `rock.wet.dark` set is bound to a new pair
      `hkWet` (the Wet Cells' rock, cap, cones and landing, keep .85); the rock is still a plain lathe to the bed (28 m at
      the Needle's foot), no ledges, no weed below the crust band.
- [ ] (Oct 5 2026) The new hosts' blemishes: the bridge graph's pods ignore a type's bearings (`fits` consults
      `avoid(yl,h)` only: on K a pod can land on the porch arch, on the Attraction beside a great spire; `avoid` wants
      the bearing); the tideline crust on C and the Stack is a ring round the axis, not round each leg or piloti; Sky J
      is not a host (its plates reach far past the glazing). The Library's and the office's rust passes are left out.
- [ ] (Oct 5 2026) The biome, first bind (89-city-biome.js): **no cinder pines** (0 placed: the city map has no lava field
      and its headlands are karst, so the `cinder` zone is empty; a lava tongue or a `salt` spray band on the headland slopes
      would bring them) and no mat-reed beds (the kit's beds want still fresh water at y 0 inside the river's `flow` band; the
      mouth is salt); the kit roots only its cliff figs on the rock (55-trees drops every other species where karst > .02),
      so the tops' fan-crowns, ferns and shrubs are the city's own pass on the kit's builders (`ysBioKarstForest`), not the
      kit's zones; the dress pass reads the stacks' faces off the 10 m heightfield, so a root curtain or fern can stand a
      metre or two off the analytic wall where the facets do; (Travis's karst cards, clumps on the crowns and vines over the
      rims, were drawn under the biome's and doubled it: dropped the same day, the sets stay in the library); the biome's foliage materials carry
      no `portUWsh`, so a mangrove's prop roots do not fade under the sea; `window._biome.fauna` reads 0 birds and
      swimmers though 1766 fauna instances were built (the fauna pass returns its counts under other keys: read
      `BIO.stats['nwbay/fauna']`); the far impostors beyond the floor's LOD bands stood on the port's red-soil paint (the ground is re-keyed now)
      (the ground painter item above); `Q` .55 is the density knob (3.0 M triangles; 1 would be ~5.5 M, over the budget).
- [ ] (Oct 5 2026) The building editor's live view is a preview, not the build: a live building's label is not made
      (93-labels builds once at load), its ROOM/SPOT records are not in the Rooms overlay until it is rebuilt, and a
      deleted building keeps its label, its REG volume (the inspector still names it) and its MARKS until the next build.
      Hosts and grown pods cannot be deleted live or by `YS_EDITS` (they are `PLACE.hosts` records; the hosts' plain meshes
      are merged across the city without owners by `ysMergeHostMeshes`); the tideline, the bridges and the mole quays carry
      no owner (built with no frame) and are not selectable. A live placement reseeds the lineage's rng() (the builder's
      `reseed`), so a later live draw from it (none today) would differ from the build. Raycasting a click against the
      merged city meshes has no BVH: a selection can take a second.
- [ ] **The shared Ancients MAT takes library sets** (`KMAT.bindMat` with `KMAT.ANCIENT_TILES`; materials.json), except `rust`,
      which stays procedural: the library rusts smear into stripes on the stretched beam and tank UVs. ?mat=proc shows the old look.
- [x] **The Highlands families take the material library** (2026-10-06): logs, scale, rubbleW, bamboo, bmat (materials.json; tint.colour keeps the
      warm ones warm). The maps are in dist/ys.tex.<key>.js beside the pages (the city page would pass 16 MB). ?mat=proc shows the old look.
- [x] **The Voth embassy takes the material library** (2026-10-06): vpTile (roof.tile), vpBanco (earth.banco), vpMosaic (patterns/dalab/mosaic).
      vpBanner stays procedural (banner-hung is plain cloth: the device would go). ?mat=proc shows the old look.
- [x] **The Port kit takes the material library** (2026-10-06): containers (pkCont, metal.container) and paving (pkPave, concrete.slab), at
      their metre UVs (tiles 3 and 16 in the bind). The paving set's joints read fainter than the procedural 4 m grid; pkContR and pkPaveR stay procedural.

## The Order's chapterhouse on core/hall (ys_hall_chapter, kit sheet, 2026-12-07)

- [ ] **The conch is a ribbed drum, not a spiral body.** `vncDraw` sets the relief rings, the round windows, the door and the cone at
      the drum's radius and height, so the conch (`D.drum`, `yshConchGeo`) can only press grooves in (two helical ribs, 3 percent
      deep): no whorled apex, no flared lip. A conch's lip round the door would need a drawer hook for the drum's door.
- [ ] **The urchin spire is short.** The record's tower is 15.65 m (the host's tallest civic roof plus a storey), about 6 m over the
      shell vaults: the urchin test sits low and reads squat from the street. A taller spire would need the record's height.
- [ ] **Doors and rooms in Ys's registries.** Ys's `every-building-has-a-door` reads `MARKS`: the chapter's volumes take a building
      id of their own (`ys_hall_chapter#i`, not an `HYK_PLACED` index) and the street gate is marked as its one door. The doors
      `vncDraw` draws are not marks, its rooms are not `ROOMS` and its pieces are not `SPOTS` (the interiors pass and the life layer
      do not see them); the cuts' pieces are the catalog's (94h).
- [ ] **The world-UV clones drop the library's hooks.** The shell, barnacle, mosaic and concrete items are clones of Ys's instanced
      materials with `vWorldUV` (the drawer stretches one box over a wall); `vWorldUV` replaces their `onBeforeCompile`, so the
      library's specular and tiling break-up (79z) and the underwater tint are not on them (the chapter stands on land).
- [ ] **The gate's arch is shell.** `vncDraw` builds the parabolic arch in the wall's item; the scallop fan stands on its crown
      between the pylons, its flat foot above the arch's haunches (the arch is not hidden, but the fan's foot is open air at the
      sides).
- [ ] **The labels name every room** (the drawer registers each room with `vnReg`), so the sheet's labels crowd the chapter.
- [ ] **On the kit sheet only.** The city still draws the vendored `port_order_chapterhouse` in the foreign quarter; placing the
      reef-scriptorium in the city is core/hall's C5.

## Voth census trades (2026-10-19)

The table `YS_TRADES` (`src/89x-ys-trades.js`) says which building carries each of the Voth city's 44 trades (`tools/trades_census.json`); `verify.py --assert` checks it (`voth-trades`). 25 carried, 2 partly, 10 gaps, 7 na of 44.
Ys: the city page (`dist/ys.html`) carries the table; the kit and mock pages do not.

Missing buildings (gaps) and partly carried trades:

- [ ] bakers: a bakehouse: hyk_shop_food sells food but bakes none (fire-cooked food is lore)
- [ ] butchers: a butcher's and slaughter shed (the fishmonger hyk_fishmonger is the sea's counterpart)
- [ ] brewers: a brewhouse or still
- [ ] tanners: a tannery (hides, and the sharkskin and ray-leather the sea gives)
- [ ] customs officers and clerks: a customs house on the main quay (the Treasury, hyk_treasury, is the Archon's)
- [ ] healers and nurses: a Hykkousoi house of healing (the Ancient hospital is a ruin host, not a Hykkousoi building)
- [ ] river bargemen and quay hands: a river quay and barge landing on the river that runs into the bay
- [ ] orchardmen: an orchard on the north-west bay's land (the biome kit biomes/nwbay has the trees)
- [ ] dairymen: a dairy byre behind the farmhouses
- [ ] swineherds and duck keepers: a sty and duck coop beside the farmhouses
- [ ] town guard: a watch house (the Ancient police station is a ruin host, not a Hykkousoi building)
- [ ] priests and undertakers: no burial ground or undertaker (the most sacred sites lie on the sea bottom)
