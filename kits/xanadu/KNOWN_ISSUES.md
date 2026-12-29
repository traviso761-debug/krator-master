# kits/xanadu: known issues

## Defs past their lot

The footprint rule (`README.md`, "Footprints"): everything a def draws stays inside its `w x d`. Every garden and water piece
does since 2026-11-10 (`tests/test-footprints.js` fails if one leaves it). The defs below did not when the check was written;
the test lists them in `KNOWN` with these overhangs, fails if one grows by more than its 0.25 m tolerance, and says when one is
back inside (take it off both lists then). Measured headless in `XAK` (no Vale biome: the kit's own crowns, fitted to the lot),
the worst of up to five variants, townsfolk left out; "past" is metres beyond the lot line, then the kit items that reach
furthest.

What reaches over, by kind:
- **pennant lines** (`vRope`, `xnPennants`): strung from a roof to a post set outside the lot (`S.w/2+4`, `W/2+7`, the
  temple's and the Ortaköy mosque's lines to the quay): the shops, the guilds. The fix is the post inside the lot (or the
  line to the house's own corner), house by house. The three middle houses, the smithy, the farmhouse, the temple and the
  monastery (and their paint and dress twins) measure back inside their lots on 2026-12-01 and are off both lists;
- **retaining and landform masses** (`xBatS92`, `xEarthB`): the hillside quarter's terraces (16 m), the amphitheatre's bank,
  the prison's cliff, the barracks' wall: the lot is smaller than the ground the piece stands on;
- **yards and works spilling over**: the shops' stalls and barrels, the dairy's pots and posts, the watermill's race and
  tail water, the windmill's sails (`vPost`, `vWood`), the mine's and the ice cave's boulders, the quay's mooring cones;
- **the barge** (`xa_barge`, lot 36 x 14): its lot is turned 90 degrees to the hull (the hull runs along z, 29.6 m, in a
  14 m depth): the def's `w` and `d` want swapping, which moves Erewhon's placement of it;
- **held** (the citadel, other sessions' work): `xa_pleasure_dome_bay`;
- the `_palopo` defs repeat their base def's builder in the Palopó paint.
- the dress twins in `extra/` (88f's `xa_monastery_white`, 88h's `xa_grand_temple_gold` and `xa_monastery_violet`, Gihon's,
  2026-11-23) draw their base def's builder in another dress: each carries its base's overhang, and goes back inside with it
  (both monasteries did, 2026-12-01).
- **the city gate** (`xa_gate`): its rear guard stair (345aaaee8) ran straight 12.5 m back from the walk, 4.43 m past the
  lot; since 2026-12-01 it is a switchback (a top landing at the walk, two `xnFlight` flights round a half-landing) inside
  the lot, and the gate is back to its recorded 1.50 m (the front's stone and flags).

| Def | Family | Lot | Box (worst variant) | Past (m) | Furthest |
|---|---|---|---|---|---|
| `xa_poor_a` | Housing — poor | 18 x 16 | x -4.41..9.68, z -3.80..8.42 (v0) | 0.68 | vRope 0.68, vStone 0.40 |
| `xa_rich_a` | Housing — rich | 26 x 30 | x -11.25..11.25, z -6.95..17.90 (v0) | 2.90 | vStone 2.90, xGold 2.76, vFlag 2.46, xConeL 1.30 |
| `xa_rich_c` | Housing — rich | 32 x 18 | x -8.56..19.10, z -6.71..7.75 (v0) | 3.10 | xTilesB 3.10, xWashB 2.95, vStone 2.00, vFlag 1.96 |
| `xa_shops` | Trade | 22 x 16 | x -14.10..23.32, z -4.28..6.00 (v3) | 12.32 | vRope 12.32, vHoop 3.18, vBarrel 3.13, vClayPot 3.10 |
| `xa_dairy` | Farms and mills | 10 x 7 | x -4.30..5.76, z -3.10..3.94 (v0) | 0.76 | vClayPot 0.76, vPost 0.66, vWood 0.62 |
| `xa_watermill` | Farms and mills | 20 x 30 | x -7.56..6.18, z -20.00..11.00 (v0) | 5.00 | vStone 5.00, xWaterB 5.00 |
| `xa_grand_temple` | Sacred | 60 x 64 | x -26.00..26.00, z -24.00..34.11 (v0) | 2.11 | vStone 2.11, xDomeW 1.78, xWashB 1.48, xPaint 0.79 |
| `xa_guild_mine` | Guilds | 34 x 30 | x -9.55..14.23, z -16.32..9.70 (v2) | 1.32 | xBoulder 1.32 |
| `xa_guild_alch` | Guilds | 30 x 22 | x -16.70..13.63, z -5.70..9.75 (v0) | 1.70 | xDomeM 1.70, xFriezeB 1.70, xOctS 1.53, vStone 1.35 |
| `xa_guild_mason` | Guilds | 34 x 28 | x -9.80..20.03, z -5.80..14.53 (v0) | 3.03 | vRope 3.03 |
| `xa_generator` | Guilds | 36 x 24 | x -12.24..19.70, z -7.98..9.48 (v0) | 1.70 | vRope 1.70 |
| `xa_barracks` | Military | 36 x 34 | x -14.40..14.40, z -21.30..16.20 (v2) | 4.30 | xBatD96 4.30, xBatW92 4.00, xPaint 3.39, vWood 2.95 |
| `xa_wall` | Military | 28 x 14 | x -14.52..12.06, z -3.52..3.52 (v1) | 0.52 | xDrumS 0.52, vStone 0.51 |
| `xa_gate` | Military | 38 x 26 | x -17.55..18.90, z -9.25..14.50 (v0) | 1.50 | vStone 1.50, vFlag 1.46 |
| `xa_arena` | Public | 58 x 64 | x -25.22..25.22, z -25.22..34.80 (v0) | 2.80 | vStone 2.80, vFlag 2.76 |
| `xa_amphitheatre` | Public | 58 x 46 | x -26.00..26.00, z -29.00..12.14 (v0) | 6.00 | xBatS92 6.00, vStone 5.87, xEarthB 5.73, xConeL 3.30 |
| `xa_hillside` | Hillside | 50 x 44 | x -23.00..23.00, z -38.00..20.50 (v0) | 16.00 | xBatS92 16.00, vStone 15.69, xEarthB 15.46, xBatD96 2.60 |
| `xa_temple_ortakoy` | Sacred | 60 x 44 | x -29.00..48.00, z -18.82..29.45 (v0) | 18.00 | vRope 18.00, xWaterB 7.45 |
| `xa_house_turk_a` | Housing — middle | 22 x 20 | x -9.20..9.20, z -7.05..10.79 (v0) | 0.79 | vDoorLeaf 0.79, vStone 0.70 |
| `xa_shop_turk_b` | Trade | 20 x 18 | x -6.75..9.25, z -6.25..9.28 (v0) | 0.28 | vRope 0.28 |
| `xa_barge` | The Sultan | 36 x 14 | x -7.27..7.27, z -14.80..14.80 (v0) | 7.80 | xConeG 7.80, xBulbG 6.56, xGoldB 4.10, xPaint 4.00 |
| `xa_quay` | Dockyard | 34 x 16 | x -16.20..16.20, z -3.70..9.53 (v2) | 1.53 | xConeP 1.53, xPaint 0.77, vWood 0.45 |
| `xa_prison` | Military | 40 x 30 | x -20.00..20.00, z -18.00..6.00 (v0) | 3.00 | xBatS92 3.00 |
| `xa_ice_cave` | Sacred | 30 x 32 | x -13.72..14.23, z -12.72..17.37 (v0) | 1.37 | xBoulder 1.37 |
| `xa_pleasure_dome_bay` | The Sultan | 76 x 90 | x -32.80..32.22, z -28.25..51.27 (v0) | 6.27 | vWood 6.27, xConeG 4.56, xArmG 2.89, xHipG 2.75 |
| `xa_poor_a_palopo` | Palopó paint | 18 x 16 | x -4.41..9.68, z -3.80..8.42 (v0) | 0.68 | vRope 0.68, vStone 0.40 |
| `xa_rich_a_palopo` | Palopó paint | 26 x 30 | x -11.25..11.25, z -6.95..17.90 (v0) | 2.90 | vStone 2.90, xGold 2.76, vFlag 2.46, xConeL 1.30 |
| `xa_rich_c_palopo` | Palopó paint | 32 x 18 | x -8.56..19.10, z -6.71..7.75 (v0) | 3.10 | xTilesB 3.10, xWashB 2.95, vStone 2.00, vFlag 1.96 |
| `xa_shops_palopo` | Palopó paint | 22 x 16 | x -14.10..23.32, z -4.28..6.00 (v3) | 12.32 | vRope 12.32, vHoop 3.18, vBarrel 3.13, vClayPot 3.10 |
| `xa_house_turk_a_palopo` | Palopó paint | 22 x 20 | x -9.20..9.20, z -7.05..10.79 (v0) | 0.79 | vDoorLeaf 0.79, vStone 0.70 |
| `xa_shop_turk_b_palopo` | Palopó paint | 20 x 18 | x -6.75..9.25, z -6.25..9.28 (v0) | 0.28 | vRope 0.28 |
| `xa_grand_temple_gold` | Gihon (src/88h) | 60 x 64 | x -26.00..26.00, z -24.00..34.11 (v0) | 2.11 | vStone 2.11, xDomeG 1.78, xWashB 1.48, xPaint 0.79 (the Grand Temple's own) |
| `xa_serai` | Lake trades (src/87k; measured 2026-11-24, Stage 8 B9) | 46 x 46 | x -20.30..20.30, z -20.36..23.27 (v0) | 0.27 | vIron 0.27 |
| `xa_fish_racks` | Lake trades (src/87k; measured 2026-11-24, Stage 8 B9) | 16 x 11 | x -4.56..9.00, z -3.04..2.41 (v0) | 1.00 | vPost 1.00 |
| `xa_ghat` | Dockyard (src/88k; measured 2026-12-29): the step up on to the landing from the shore | 24 x 16 | x -12.10..12.10, z -8.50..8.05 (v0) | 0.50 | vStone 0.50 |

`xa_lighthouse` throws in `XAK` (`FRAME_HOOKS`, the lamp's turn hook, is a page global the sheet and Erewhon carry): the test
skips it (`BUILD_FAILS`); measured on the page it is unchecked.

## The Xanadui fort (2026-11-16, `src/80f`-`80g`; `settlements/strongwall/PLAN.md` section 5)

- **Interiors only where a page takes them, and only for a KEPT fort** (F4, 2026-11-22). The interior set `xanadu-fort` is written
  in `src/80g-xa-fort.js` from the plans (not in `kits/interiors/sets/xanadu.js`: XFORT loads after the interiors bundle), and is
  registered only on a page with the interiors core (settlements/xanadu's 69d: Strongwall's page, on by default there). The kit
  sheet has no interiors core, so on it every fort building stays solid and every door locked, as before. A damaged or ruined fort's
  item is a skip (its keep has lost storeys, its ranges their roofs, or it stands as low walls), so its buildings stay solid too.
- **Still solid in a kept fort**: the towers, the gatehouses and the barbican (their tops are walked, their insides are not: no
  chamber is drawn in them), the keep's chapel on its roof (no stair to the roof), the granary (no door), and the stables and ore
  shed (open sheds). The watch fort's keep, magazine and barracks are planned like Strongwall's; the gate works have no building
  with a door.
- **The walks (F4b, 2026-11-23; `XFORT.walks` in 80f)**: the walk no longer runs through the towers and gatehouses. It runs between
  them and climbs each kept tower it meets by a flight up the walk onto its top (the parapet opened there), and the tops are walk
  floors. Where an ordinary flight (0.17 m risers) has no room, a **steep stair** (0.20 m on 0.25 m treads, slope 0.8, within
  core/walk's step) climbs instead: Strongwall's gate towers and the towers on its short back walls (2026-11-23). Every standing
  tower of every fort is climbed and every piece of walk is reached (`test-fort.js` holds both). What is left: a **gate block is
  not crossed** (its gatehouse roof carries the main gate's pavilion; each gate tower is climbed from its own side, and the
  gatehouse roof is not walked); a fallen tower ends the walk at its face; a curtain's last metre past a gate tower at a free end
  (the gate works' stubs) is the wall's cap, not walk. The flights stand on the walk, so a walker on the walk steps up them; the
  plan's stairs are kept where they land on plain walk, and stairs are added where a piece of walk had none (`extra: true`).
- **A breach's broken ends and a burnt gate** (2026-11-23): the wall steps down into a breach in three or four ragged courses from
  each side (hashed per breach, each side within its third of the gap); a burnt gate keeps a charred stump at each jamb and a leaf
  fallen flat on its approach (seated on its lowest points), the passage behind still its dim back. The courses are whole blocks of
  the wall's body (no broken stone faces), and the burnt wood and walls are tints, not textures, until `wall.limewash.scorched` and
  `wood.gate.studded` are wired (delivered 2026-11-17, in the library; their prompts in `core/materials/PROMPTS-archived.md`,
  section 61 on the integration line, with `wall.rubble.limewash`).
- **What a placement can ask of a fort** (2026-11-23, for `settlements/marches`): `o.outline` (a watch fort's convex ward) and
  `o.gateEdge` draw `XFORT.plan(o)` instead of the size's fixed plan (such a fort gets no interiors: the set's item is planned on
  the fixed plan); `o.seed` is the fort's look and `o.damageSeed`, when given, what its damage is hashed from, so one fort keeps its
  look through its three states; a damaged fort's gun whose wall was breached or whose gate burnt lies wrecked inside, its barrel,
  carriage and a wheel seated on the ground (a ruined fort's guns were carried off); `xa_fort_post` takes `o.fort` (the fort it
  answers to) and `o.rota` (4 by default), on its group (`userData.post`) and in `window._xaPosts` with its place (not on its core/tags volume: the vocabulary has no such key). The interior set
  is not planned for a custom outline, and a custom fort's lot (the def's `w`, `d`) is still the fixed plan's.
- **The beacon fort** (`beacon:'ancient'`, 2026-11-23, the Beacon's B6; `xa_fort_beacon` is the watch fort with it, or a page passes
  it to `xa_fort_watch`): the Ancient lamp's plinth in the keep's place (three white storeys, the yellow Chapel of the Beacon with
  gilt corners and finial, the slewing ring and yoke, the lamp's centre at 22 m: `window._xaBeacons`), the keep's fire basket gone,
  a stone cable cover in the main gate's passage; ruined, the plinth is the ruined keep and the lamp head lies thrown down by it.
  The **lamp head** is the Ancients' piece (`kits/ancients/pieces/89p-anc-beacon-lamp.js`, B5, 2026-11-23), mounted on the yoke
  where a page has it (the kit sheet does: `build.py`; Strongwall's page does not, and draws no beacon fort): live meshes sweeping
  once a minute, `window._xaBeacons[i].lamp` the handle a page drives (bearing, shutters, on); ruined, its wreck lies seated by the
  plinth. Its beam shows only where `xLit()` (a lit page). Not here: **the generator house** (outside the fort, the Beacon's page), a damaged
  plinth's dark lamp and cut cable (the page's), and **the plinth's rooms** (the Beacon's sheet P: the switch room, the signal room,
  the Lamp Watch, the chapel): a beacon fort gets no interiors yet, its keep's item being the three-storey keep's.
- **The kit's flat roofs are lidded** (found 2026-11-23 on the beacon fort): 72's `xnParapet` draws its cap as one slab over the
  whole roof at the parapet's height (`vB('xPaint', x, y+h, z, w+.04, .08, d+.04)`), not a coping on the walls, so every parapeted
  roof in the kit is closed at parapet height and anything set on the roof below it is hidden. The plinth stands its lamp's ring
  on that cap (`xnFlatRoof`'s returned top). Fixing the helper changes every Xanadu page: it waits for the all-builds rebuild.
- **What a host plan can ask** (2026-11-23, the House of the Tempest's asks): `xfDrawPlan(P, G, o)` draws a plan handed in (XFORT's
  record shape) with the fort's states, burnt gates, guns, walks and records; `o.skip` leaves a piece to the host, `o.drawBuilding`
  draws a host's own, `o.burnt` burns more roofs, `o.mainGate` names the gilt gate. A record's height is its own `y`, else its
  ward's (`XFORT.recY`): a raised ward's curtains, towers, gates, buildings, guns, heaps, stairs and walks stand at its height
  (but **nothing is drawn under it**: the host draws its talus; and a wall of a lower ward that meets it needs a stair of its own).
  A keep takes `b.doors` (a door on any face at any height) and `b.passage` (a gate passage, rising): the passage is **portals and a
  walk strip, not a carved tunnel** (the keep's battered storeys would lose their faces), so a walker passes the solid foot as
  through a gatehouse, and a keep with a passage gets no interior body. A tower of kind `great` or with `signal` carries the
  fire's basket and four bronze signal mirrors. `xfIxHost(key, P, name)` gives a host's def its interior item from its plan
  (`range`, `stable-range` among the ranges); a host still drawing its keep or towers itself gets no rooms in them, and **a raised
  ward's buildings get no rooms within one def**: the kits' auto bodies (kits/iziz-vernacular 69e6) match a block in the builder's
  frame, which a ward's raise (`xfAt`, through `KOFF`) is not in, so their rooms would be sealed in solid blocks. A host keeps a
  raised ward its own def placed at its height (the House's inner ward is), where it stands at 0 and is furnished.
- **The Marches' outside works** (the wayside shrine, the stable yard's cistern and trough, the road: `settlements/marches`
  `src/80m-mr-works.js`, keys `mr_*`) are the kit's to take when that build is merged; they are not here yet.
- **The monastery size** (`size:'monastery'`, the House of the Tempest round the Qiblai kit's violet monastery) is not built: its
  blueprint is another session's (`settlements/strongwall/tempest/`), and the Qiblai kit is not on this sheet.
- **The sheet is over its showcase budget**: 6.71 M triangles against 6.0 M (`targets/sheet/89z-rows.js`; reported, a failure
  only with `--strict-budget`). The forts are about 0.44 M of it (a page of the four fort defs alone), so the sheet was near
  6.27 M, already over, before them.

- **`xa_ghat`'s wet steps are a stand-in** (`extra/88k-xa-landing.js`, 2026-11-23): the library's `stone.cut` (the kit's `vStone`)
  darkened to 55 % until `stone.ghat.wet` is delivered (`core/materials/PROMPTS-NEEDED.md` section 59); then the wet steps,
  the weed line and the washing slabs take it.

## As built (the 2026-12-07 sweep; the fixes named are on their branches, not on `main` yet)

- **`kbake` baked the door leaves unnamed** (`settlements/xanadu/src/30-kit.js`): 69e5's `IZDOOR` leaves are kit items, and an
  unnamed InstancedMesh reads as wall, so the citadel's 208 doorways and the Pleasure Dome's 28 street doors read "not opened"
  though cut. Fixed in 68e19c295 (`claude/citadel-asbuilt-fixes-f037b1`): `door leaves <item>` and `userData.doorLeaves`. One
  Dome door is still open: `favourites>stairR#1` meets mesh 0.32 m past its wall line (a rotunda drum panel or the stair-head
  balustrade in 78d `xdomeStairs`).
- **The Pleasure Dome's rooms were rectangles** that left its 1,134 m² hall and 924 m² bath court unclaimed; fixed in 68e19c295
  (`kits/interiors/sets/xanadu.js`: 31 rooms on 78c's own outline, 0.32 m inside the 0.64 m walls).
- **The four ornate dars' street doors were sealed** by 78n `xcDar`'s zellige portal, one 4.6 x 4.6 m panel over the doorway;
  fixed in 10ea127c2 (a frame round the cut opening). Check Xanadu's and Qiblai's other portal frames.
- **81 tall pieces stood into the citadel's vaults** (78n's pointed barrels and muqarnas cornices); fixed in 68e19c295 with
  vault records on the rooms (`kits/interiors`, on that branch).
- **`80g` `xfDrawPlan` draws each curtain whole, cut only at breaches, and takes towers as solid**, so a curtain runs through a
  hollow keep's storeys (the Tempest's utse: `settlements/tempest/KNOWN_ISSUES.md`). Not fixed. Look for a curtain segment
  through a tower marked hollow or inset in every fort on 80g (Erewhon's citadel, Xanadu's walls, any Qiblai fort).
- **The scrap houses' doors are planned through solid battered blocks** (`xBatW`, `xWashB`, `xEarthB`). Corrected by the
  2026-12-08 sweep: `hollow=True` on XAK (the 12-07 entry here) does not open them, since hollow mode swaps only blocks matching a
  shell of the def's interiors-set item, and the arcologies session reverted it. Fixed for Theodiga only, by door cuts on the
  flattened prototypes (`8ay1b-th-town-doors.js`, 6f5265dbc; `README.md`, "What hollow mode does not cover"). Still open on every
  other build drawing `xa_scrap_*` with interiors: Scrap Xanadu (`claude/scrap-xanadu`), Drum's vernacular, any isle or town
  with the `xanadu-scrap` set. Move 8ay1b into this kit (or core) and call it from each proto.
- **The scrap set left `vnBody` undefined** (its 88u houses call it, but `kit_bundle.py` took `HOLLOW_VERN` only with `modular`):
  fixed in 5bc9bf038 (`modular or scrap`). Check other option sets that skip a hollow their fragments use. **Open on `main`:**
  FLOATING_MED reads 17 against a baseline of 16 since the 88l mine works (35ae654ee) (the integration round, 2026-12-08).
- **The modular draw test never measured** (`tests/test-modular-draw.js` read the record off the wrong group); fixed in 4d97fb15b
  (`claude/xanadu-modular-plan-982fd6`). Measured, the records' triangle estimates run up to 1.4x low. The same template is in
  `test-scrap-modular-draw.js`, Qiblai's QMOD and the other modular kits: grep for a cap check that reads `userData` off the
  top group.
- **The kit sheet threw "vnBody is not defined"**: 88r drew modular houses hollow on a page with no Vernacular hollow bodies;
  fixed in 4d97fb15b (`ownHollow` needs `typeof vnBody === 'function'`). XSMOD (88u), QMOD and the halls on `vnhDraw` may assume
  the same.
- **Open, pre-existing**: `tests/test-scrap-modular-draw.js` fails (`vBeam` not defined in 88u); a dark horizon line shows in
  `xanadu-modular.html` shots; Godot's `XaFurnish` fits no bed in some small upper bedrooms by the stairwell (5 of 72 modular
  entries, 42 of Erewhon's laid lots; the 5 modular entries are fixed, see below).

## Modular estimates (2026-12-07, `extra/88p`-`88r`)

The record's triangle estimate (`XMOD.PARTS[*].tris` plus the frame's, `H.tris`) is a rough guide, not a count: over 360 menu
houses (120 a wealth) it runs from 0.45 x to 1.4 x of what `xmodDraw` makes (median 1.09 poor, 0.92 middle, 0.82 rich).
`tests/test-modular-draw.js` measures the drawn count since 2026-12-07 and holds it under the cap plus 10 % (`CAPD`). The worst so
far is a middle house at 12,170 against its 12,000 cap.

**Re-estimating the parts does not pay** (measured 2026-12-07, a least-squares fit of the drawn count on each part's count, the
storeys a wealth and the perimeter by storeys): the fitted estimates still range 0.69 x to 1.94 x. Most of the error is the
frame's own geometry (bays, returns, battered walls), not the parts' numbers. The cap is only a check (`RULES['under its cap']`);
the fill drops nothing by it. So new estimates would change `H.tris` and the pinned digest but move no house. If the cap is
ever to bound a town's draw cost, it should count the drawn mesh: Godot's pack meta already holds each menu house's real `tris`.

## Modular houses in Godot (2026-12-07, MC9's first half)

- **Fixed: every menu entry sleeps someone.** The upper bedrooms beside the stairwell are 2.2 m deep, less than a bed's
  length, so `godot/xanadu/xa_furnish.gd` laid no bed in them (`xa_mod_middle#8`, `#9`, `#19`, `xa_mod_rich#10`, `#23`). The
  placer now turns a bed a quarter, along the back wall, when the room is too shallow for it head to the wall, and retries a
  bed a crowded room could not take turned the other way. `godot/tests/xa_furnish_test.gd` now holds every entry to a bed.
- **Erewhon's laid lots: 42 still short of beds** (of 573 sleepers, 608 bed places in all). The test prints the shortfall by
  key: `xa_poor_a` 18, `xa_grand_temple` 14, `xa_poor_c` 13, `xa_mid_a` 12, `xa_temple` 6, `xa_house_turk_a` 6. These are the
  older houses' single furnished room (capped at `MAX_ROOM`) and the temples' monks, not the stairwell case: a poor family
  of five in one room has two pallets. Whether the rest sleep on floor mats or the lot's head-count is too high is a call
  for the sim (`core/simulation`), not the placer.
- **The probe reads facing as well as count** (2026-12-07). Two causes kept rooms shut:
  - **A plane inside a wall** (fixed in `tools/kit_rooms.py`): a blind window's plaster back, a single plane between the
    wall's two faces, made the count odd in `xa_rich_c`'s and `xa_house_turk_a`'s upper rooms. A room is now open also when
    no more than one ray's first crossing is a back face (the ray leaving a mass it started in). Over both packs the facing
    test agreed with every room the count called open; `xa_rich_c` and `xa_house_turk_a` are hollow in Godot now.
  - **Rooms in solid blocks** (not fixed): `xa_caravanserai` 18/21 rooms open, Qiblai's `qb_gate_market` 6/26,
    `qb_hall_decree` 4/9, `qb_monastery` 22/27. The caravanserai's ground storeys are 6.4 m longer a side than their inset
    plan (69e6 `VAUTO.match` allows 5 m) and its front ranges stand 1.75 m off the plan's centre, so they are drawn solid; its
    drawer cuts no ground-floor doorway either. The fix reaches 217 to 253 pages: `TODO.md`, "Ride along with the next
    all-builds rebuild".
- **Option entries in the seed menu.** `kits/xanadu/mod-menu.json` lists the town options (frame, trade, small) packed as
  their own entries, `<key>~<tag>#v`. The pack runner sets `XMOD_PROTO_OPTS` in its sandbox around an option's proto call,
  and 88r's `xmodBuild` takes frame, trade, small and mix from it (`XAK.proto` passes no options, and `kit_bundle.py` reaches
  99 pages, so it is not edited); the proto is renamed to its menu key, since `KCITY.flattenProto` caches by name. Tested
  with a two-option menu (the fisher's yard and the ghat frame came out with their own triangles, every room hollow). The
  lists were empty until MC3 named the lake towns' combinations; they hold them now (2026-12-08: 16 poor, 18 middle sets, from\n  `settlements/xanadu-lake/tools/lake_mod_menu.js`). A lot whose options the menu does not list draws its plain entry, and\n  `XMODCITY.lotPick` drops its options and flags it `approx` so the page draws the plain house too.
- **The probe skips screens.** `tools/kit_rooms.py` no longer counts a jali or a pane (a material matching `jali|glass|glaze`)
  as a crossing: a ray out through a jali window crossed one plane and called seven open houses solid. No earlier item's
  result moved.

## Kit ports (2026-12-15, the `xanadu-bandits` pack)

- **Fixed: the Black Ninth's rope rails hung as 32 m lines at y 3.95 with no posts.** They stand on stanchions now (82091fec5,
  `extra/88zh`, `88zk`; the same commit seats the Glass-Eaters' signal mast on its deck,
  `kits/yuni/src/59j-yu-glasseater-parts.js`). Check any `vRope` line drawn without posts. (sweep 2026-12-16, kit-ports)

## The public garden's gates are walled shut (2026-12-26, open; Erewhon's town in Godot opens them)

`buildXaGarden` (`src/81-xa-public.js`) draws the front wall and its coping the garden's whole width, and three `xnRoom` panels in it, across
its three open arches: 1.46 m of wall stands in every gate. Fixing it in the source reaches 315 pages, so it waits for the next all-builds
rebuild: the wall and coping in pieces between the arches (u -7.6..-4.4, -1.8..1.8 and 4.4..7.6 free), no panels. Until then
`godot/erewhon/er_town.gd` cuts the gates into the loaded piece (`GARDEN_GATES`, `_gaps_in`); every other town that lays `xa_garden` has them shut.

Erewhon's pack (`godot/data/erewhon/kits/xanadu.glb`) is older than this source. Its `xa_harbour_quay` was exported again on 2026-12-26 (lamp
posts and bollards up to their heads, `src/88f-xa-harbour.js` of 2026-12-12) and put in the place of the old one. The stone and flags of
`xa_harbour_quay`, `xa_ghat` and `xa_governor` are of 2026-12-26 (the flags at their decks); the other 139 pieces are as they were.

## The low quay, `xa_quay` (2026-12-25)

- **Its origin is its waterline**: the paving stands 1.18 m over it, and the three boats and the mooring posts' feet lie in it. A
  town seats it at its water's own level: a laid plan gives its `y` as the lake's (Erehwon since 2026-12-25).
- [x] **Fixed in every town (2026-12-26): 46 lots were seated by their deck, 0.3 to 2.4 m over their lakes, their boats in the
  air** (Erehwon City 5, Gihon's page 1, the south isles 3, the lower lake's villages 10, Pher 3, the lake towns 20, Lightwall 2,
  Theodiga's villages 2). `godot/xanadu/xa_shore.gd` does it at build time, on whatever ground the town is drawn on:
  `seat_quays` slides a quay out along its own axis until its boats have water and no ground stands over its paving (up to 22 m on
  the page grounds: the plans had many of them up the beach), `build_landings` lays stone steps from its deck to the land and a
  footing under a block over a deep bed, `add_quay_colliders` gives its shapes. A new town calls the three, or goes through
  `xsphere/xs_lake_town_build.gd`, which does. A quay on masonry the ground does not know of says so with `land_y` and `land_d`
  (East Isle).
- The lower lake villages' ten quays also faced the land; they are turned round. Check: `godot/tests/xa_quays_test.gd`; pictures of
  any of them: `godot/tests/xa_quays_shots.tscn`.
- [ ] **Not looked at in the open world itself**: its drawn ground (`godot/data/xanadu-drawn`, git-ignored) was not in the checkout.
  Bay Isle's and West Isle's berths are found there for the first time: look at `quay_slides` and `quay_landings` (`unreached`) in
  their mounts' stats.
- The boats' inner ends lie 0.9 to 1.7 m inside the quay's own stone (`buildXaQuay`, `src/87c-xa-erewhon.js`: hulls from z 2.6,
  the block to z 3.6). It reads as boats moored end on; moving them out is a change to the piece, which every page with the kit
  takes.
