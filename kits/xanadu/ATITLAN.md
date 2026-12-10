# The Atitlan stone houses (kits/xanadu, 2026-12-08)

The houses of Lake Erehwon's twenty lake towns (`settlements/xanadu-lake`), in the manner of Lake Atitlan's hill towns
(San Pedro, Santa Cruz La Laguna, Santa Catarina Palopo, San Juan La Laguna) in the Sultanate's dress. They are narrow houses of
the lake's own stone, two to four storeys, 6 to 10 m wide on 6 x 8 to 10 x 12 m lots, packed wall to wall up the slopes. Each is
lime-rendered and painted in the Xanadu kit's washes, part-rendered (a bare top storey) or left as bare fieldstone rubble with dressed quoins. They
have flat roofs with a stone coping, roof terraces, roof pavilions (a chhatri with a gilt dome) and pergolas, corrugated sheet in
red and blue, balconies with cast balusters or iron rails, tiendas, iron doors and window grilles, copper cisterns, washing
lines and prayer flags. Their walls are painted in the huipils' brocade. The Xanadu flourishes are Tibetan window surrounds, the
maroon star frieze under a parapet, the eight-spoke wheel and lotus murals, the pangden cloth awning, the roof pavilions and
prayer flags.

**Stone, not concrete (the owner, 2026-12-08).** The first take was concrete block with rebar stubs on the roofs. The owner
ruled it out: the Xanadui find a builder's ends, rebar and the like, vulgar to show, and may not have concrete at all. Nothing
is left standing for a next storey; the bare walls bind `rock.old_stone_wall` (fieldstone rubble) and the courses, quoins and
copings `stone.cut`. The MAT key is still `xatBlock` (the walls) so the record's finish names stay.

The set is opt-in: `xanadu.py`'s FILES do not list it, so XAK and the pages that take the kit are unchanged.

| File | What |
|---|---|
| `extra/88ob-xat-record.js` | `XATMOD`, the record (`[G data]`), a spec on `core/modhouse`: frames, parts, the menus by wealth, the rules, the mural table, the lot table |
| `extra/88oa-xat-mat.js` | the materials and kit items (`xat*`), each bound to a library set by `materials.json` |
| `extra/88oc-xat-parts.js` | `XATMOD_DRAW`, one part per slot; the mural sets' materials (`MAT.xatM_<id>`) |
| `extra/88od-xat-houses.js` | `xatDraw(H, O)`, the frame; the defs `xa_atl_poor`, `xa_atl_middle`, `xa_atl_rich`, the retaining wall `xa_atl_wall`, and the showcases `xa_atl_street` and `xa_atl_hill` (the slope forms on a 35 degree hill) |
| `tools/xat_murals.js`, `tools/bake_murals.py` | the procedural mural painter and its bake into the library (`core/materials/patterns/xanadu-atitlan/`) |
| `atitlan-lots.json` | the lot table, written from the record by `node kits/xanadu/tools/xat_lots.js`, for the lake plan and for Godot: lots, slope forms and their takes, the retaining wall |
| `targets/atitlan/` | the sheet's rows and views: `python tools/build.py kits/xanadu --atitlan` writes `dist/xanadu-atitlan.html` |
| `tests/test-atitlan.js` | `node kits/xanadu/tests/test-atitlan.js`: every menu house and every slope form keeps the rules; the forms take every lot drop to 8 m; twelve row houses abut wall to wall; negatives |

## Frames and party walls

A party wall is a lot line. The frames:

- A `row` house is exactly its lot's width and opens on neither side.
- An `end` house has its party wall on the west lot line and keeps the east side open, 0.6 m from its line (a lane's half).
- A `free` house stands 0.6 m in from both lines.
- A `step` house is a row house whose top storey stands back over a front terrace.

Lots of a row therefore abut with no gap, and so do the houses. Nothing opens or stands on a party face (the rule
`nothing on a party wall`). Below the house's ground, a skirt of rubble stone shows on a slope.

The lots are narrow along the contour and deep enough to step (Xanadu sphere 02's brief, 2026-12-08): poor 5 x 8 m, middle
7 x 9.5 m, rich 9 x 11 m.

## Slope forms

The lake towns stand on 27-45 degree hills. A house steps down its lot rather than standing on a pedestal: its own walls fill
the drop. Each house comes in six forms (the frame option `drop`):

| form | under the street floor | drop (poor / middle / rich) |
|---|---|---|
| `flat` | nothing | 0 |
| `cellar` | a 1.2 m store lit by grilles, no downhill door | 1.4 / 1.54 / 1.71 |
| `one` | one storey, 2.8 m, its door or shop on the downhill lane | 3.0 / 3.14 / 3.31 |
| `one-tall` | one tall storey, 4.0 m | 4.2 / 4.34 / 4.51 |
| `two` | two storeys | 5.8 / 5.94 / 6.11 |
| `two-tall` | a tall storey and one more | 7.0 / 7.14 / 7.31 |

The street floor stands the form's drop over the downhill front's ground; a door in the back wall opens onto the uphill
street there. Nothing opens in the buried storeys (the rules `a door onto the uphill street` and `nothing in the buried
storeys`). A slope house keeps at most three storeys over its street. **A piece's origin is its street floor**, so a plan sets
the lot's y at the uphill street behind it.

Each form takes the lot drops from its own drop up to the next form's (`atitlan-lots.json` `DROPS.<wealth>.<form>.take`).
The plan takes the form whose take holds the lot's drop across its depth, the largest form not over the drop. The skirt then
shows at most the gap between forms, under 1.75 m, and the skirt (2.5-3 m) always hides more than that. The forms cover drops
from 0 to about 8.7 m: a 35 degree slope across an 11 m lot drops 7.7 m.

## The roof stair and the roof garden

Every walked roof (flat, terrace, half) has a stair to it, so a pavilion, pergola, garden, laundry line or cistern can be
reached on foot from the street floor (the owner, 2026-12-08). The stair is an open switchback in the back light well, across
the lot's width (`XATMOD.STAIR`, `XATMOD.stairN`), two lanes of 0.9 m side by side. **It is a timber back porch** (the owner,
2026-12-09: the first take's concrete read too modern; the wooden alley porches of the photos), drawn by `88od` `xatStair`:
- posts from the yard: four on the open edge, two on the line between the lanes;
- plank landings on two joists and a rim beam;
- open flights, a tread on every step on two stringers;
- rails: picket rails on the landings' open edges, top and mid rails on the flights and ends, a top rail between the lanes;
- **a lean-to roof over the top landing**, sheeted as the house's sheet roofs on header beams, 2.4 m clear at its outer
  edge. Every post ends under a deck or that roof, never bare above the porch (the owner, 2026-12-09).

It costs about 650 triangles a storey, the stone stair's 560 (`extraTris`): under the 800 a middle house's cap leaves it. The
path, the landings' tops and the flights' lines are the stone stair's, so the walk audit and the as-built read did not move.
Each storey is two half flights:
- **Steps.** Every flight of a stair has the same count of steps, so the flights stack. That count is as many as the run
  allows up to an easy 0.13 m riser, and never a riser over 0.18 m. The treads are 0.29 m.
- **Stringers.** Each flight's two stringers run under its nosings, 0.3 m deep. The flight above clears them by its storey
  less 0.17 m.
- **Landings.** A plank landing at each end, 0.95 m at least, running 2 cm into the wall.
- **The way on.** The stair lands on the roof deck through a gap at the back parapet's west end. On a flat lot, timber steps
  rise from the yard to the foot landing. A slope house's uphill door opens onto the stair's foot.
- **The porch at each floor.** The flights stand at the lot's east end, so the landing at each floor takes the lot's spare
  width: a porch deck level with that floor, before its back door (the owner, 2026-12-09). The half landing between floors
  is the least, 0.95 m.
- **A rear door on every floor** (the owner, 2026-12-09). The foot has the ground floor's back door, and every upper floor has
  one onto its porch. On a poor or middle house each upper storey is a flat entered there. On a rich house they are the
  house's own back doors. kits/interiors plans a body's outside doors on its ground level only, so the record carries them
  as the body's `exits`; the furnishing pass (`94a`) gives each to the room whose wall holds it, so its furniture keeps it
  clear. `KDOORCUT` counts them: 359 planned, 359 cut.
- **Back windows.** They stand at the west end over the landings, 0.6 m wide, clear of the flights and the newel.

A walked roof keeps its light well at least 2.1 m deep for the stair. A sheet roof is not walked, so it has no stair. Poor
houses' upper storeys are 2.6 m, because a 2.5 m storey left 2.15 m of headroom over a free house's short run. These
rules check every house in the record, with a negative test for each:
- `a walked roof has its stair`
- `the roof stair fits`: the run, and 2.2 m of headroom (`godot/CLAUDE.md`) under the flight and under the landing above

**The walk audit** (`verify.py`, `atitlan-stair-walk`) walks every stair on the drawn mesh. Each stair records its path in
`G.userData.xatwalks`. The walker follows it every 0.1 m and checks:
- a floor within 0.3 m of the path
- each rise 0.22 m at most
- 2.2 m of headroom
- 0.25 m of shoulder room each side, at 0.3, 1.0 and 1.6 m

From where the stair lands, the walker floods the deck on a 0.2 m grid and must reach each walked top: inside the
pavilion, under the pergola, up to a garden bed, the stairbox door, beside the laundry line. Every pane in the light well,
facing out, must see nothing within 1.2 m. The audit's negatives, a post put on a landing and a window put behind a flight,
must each be caught.

The audit's first run found 82 of 84 stairs faulty. Each fault is now fixed in the drawer or the record:
- open shutters and window frames standing in the lane
- flights of unequal step counts leaving 1.94 m of headroom
- steps poking below a thin soffit
- landings 0.2 m thick
- a walk path that fought the coping
- a garden reachable only past a pavilion

All 84 now pass, with at least 2.21 m of headroom and risers of 0.18 m at most.

A rich house may have a roof garden (top `garden`) on a parapeted roof. The garden is raised stone beds along the front
parapet and down both sides. It never shares a roof with the pots top.

**The plants are sockets** (the owner, 2026-12-09: every stand-in plant becomes a socket for the biome's plants). The kit draws
only the clay pot or the bed and its earth. `xatPlant` (`88oc`) records where the plant stands through `kFloraSocket`
(`FLORA_SOCKETS`), each socket with:
- `kind`: potted, shrub, flower or tree
- `pos`: its soil, through the group transform
- `h` and `r`: how tall and how wide its crown may grow
- `holder`: pot or bed
- `culture`: xanadu

The garden's sockets are shrubs along the beds, flowers between them, and a small tree at each front corner. The world's biome
kit fills the sockets. The Godot pack carries them as each house's `floraSockets` (`tools/kit_pack.py`), and nothing in Godot
reads them yet. The verify check `atitlan-plant-sockets` holds that no leaf stand-in is drawn and every socket is held and
sized: the page has 636.

## The retaining wall

`xa_atl_wall` is a terrace edge between rows or garden plots, darker than the plinths' ashlar: rubble (dark lake stone, a
dressed coping) or render (lime over a rubble foot, a painted band). One piece has one length (2, 4 or 8 m) and one height
(1-4 m) (`XATMOD.RETAIN`); a run is pieces laid end to end. Its origin is the wall's foot at the lower ground, its face +z
(downhill), and the upper ground behind it at its top. A footing runs 0.6 m under it, and a metre of fill stands behind it.

## The palette (the owner, 2026-12-09)

The lake towns mix these houses with the Xanadu kit's own, so the walls take the kit's palette, not a pastel set of their own
(`88oc` `XAT_COL`, the names drawn by `88ob` `WALLS`):
- **Walls:** the kit's whitewash leads (`XPAL.wash`). Then come its ochre wash, a saffron, the mud render on the poor, and the
  red-earth wash of its sacred upper storeys. The Palopo dress's turquoise and cobalt (`88-xa-dress` `XPALOPO`) are rarer.
- **Trim:** Xanadu's painted trim, blue and red leading, with orange or yellow on the Palopo blues.
- **A bare house** stays the lake's grey fieldstone, like the kit's rubble.
- **The occasional pastel house** (the owner, 2026-12-09) is pastel pink or coral, on a roll of its own (`88ob` styleOf,
  `tint`), so no other house changes colour. It is about 6% of the poor, 8.5% of the middle and 10% of the rich, with white,
  blue or green trim. The Xanadu kit's modular houses take the same two colours, the same way (`88p` styleOf, `88r`
  `XMOD_WALL`): 11% of middle and 7.5% of rich houses, painted over the whitewash. Their poor houses stay earth and stone.

Of 400 houses drawn per wealth, the looks ran like this before the pastel roll, which takes its share from every column but
bare stone:

| Wealth | Whitewash | Ochre and saffron | Earth | Red-earth | Turquoise and cobalt | Bare stone | Whole-wall mural |
|---|---|---|---|---|---|---|---|
| Poor | 12% | 11% | 18% | 3% | 12% | 39% | 6% |
| Middle | 24% | 22% | 6% | 5% | 21% | 11% | 11% |
| Rich | 35% | 21% | 0 | 10% | 11% | 0 | 23% |

A whole-wall mural is now rarer, and mostly on the ground storey only: middle 1 in 9, rich 1 in 4.

## The murals

`tools/xat_murals.js` paints each set as one exactly periodic tile. Every motif is a pure function of the tile's
coordinates and the set's seed (KRAND), drawn to its nearest periodic image. The paint is hand-laid: a periodic domain
warp wobbles each edge, and brush grain lies in the paint. These ideas come from Hill Talei's painter
(`godot/hill_talei/ht_patterns.gd`). `bake_murals.py` makes each tile a library set through `tools/textures/process.py`,
so the sheet and the Godot pack read the same images.

The sets:

- **Wall** (the whole face): Palopo's stepped chevrons round a brocade bird (`chev-palopo`, `chev-lake`); San Juan's
  rows of birds and deer (`birds-sanjuan`, `birds-xanadu`); a rombo lattice; stepped stripes; the Xanadu wheel and
  lotus; and `sprites-sanjuan`. The sprites set is original pixel-sprite heroes (spear, shield, staff, banner; crest,
  horns, hood) over a row of creatures (stag, jaguar, crested bird, serpent, hound), laid as San Juan's walls. Second round
  (the owner's references, 2026-12-08): Palopo's harlequin of split diamonds (`harl-palopo`) and its honeycomb of hexes
  (`hex-palopo`); Santa Marta's broad diagonal bands with white between, house-sized (`rays-santamarta`, `rays-green`);
  Raquira's hanging triangles of white dots on red (`beads-raquira`). Santa Catarina Palopo's huipil walls: rows of stepped
  brocade diamonds over zigzag bands (`rombos-catarina`), the lake's waves in blues and purple (`waves-catarina`), and the
  eight-point star flower in a grid (`stars-catarina`).
- **Frieze** (a band at the painted span's top): the triangle band, the lotus band, the greca, `sprites-band`, Guatape's
  zocalo of green spoked roundels in yellow panels (`zocalo-guatape`), and the kit's own zigzag and lozenge.
- **Panel** (a picture beside the door): the kit's own bird and deer.

Re-run with `python kits/xanadu/tools/bake_murals.py [id ...]`. The output is deterministic.

## Switching the lake plan to it

This kit does not change the lake plan: `settlements/xanadu-lake/targets/town/` is sphere 02's. To switch:

1. Read the lot table from the record in place of the plan's own. `XL.MOD` becomes `XATMOD.MOD` (`{poor: 'xa_atl_poor', ...}`) and `XL.MOD_DIMS` becomes
   `XATMOD.MOD_DIMS` (`{xa_atl_poor: {w: 6, d: 8, h: 12, nv: 24}, ...}`). Or read `kits/xanadu/atitlan-lots.json`, which is
   the same table (the test checks that they match) with each def's frames.
2. Give the page the four fragments from `extra/` (88oa-88od) and `core/modhouse/10-core-modhouse.js`, as
   `build.py --atitlan` does, and pack the kit's `tex/` (the `xat*` families).
3. Lay lots of a row edge to edge along the contour street. Ask for `frame: 'row'` inside a row, `'end'` for its last lot (the
   open side east), `'step'` where the slope wants a terrace, and `'free'` for a lot standing alone. Pass these through the
   def's `o.frame` (or `XMOD_PROTO_OPTS` for a packed proto). A district's mix is `o.mix` (`{frame: {...}, part: {...}}`).
4. On a slope, measure the lot's drop across its depth and take its form from `DROPS` (step 3's `o.drop`). The lot record is
   `{kit: 'xanadu-atitlan', key: '<def>~<frame>+<form>', v, x, z, ry, y}`: x and z are the lot's centre; ry turns its front
   (+z) to the downhill or contour street; y is the street floor, the uphill street's level at the lot's back. A flat lot's key
   is `<def>~<frame>`, and its y is its front ground. Retaining walls are `xa_atl_wall~<len>m+<hgt>m+<fin>`.
5. For Godot, the packed pieces are in `godot/data/xanadu-lake/kits` (`tools/kit_pack.py --export-glb xanadu-atitlan`). They are
   named `<key>#v`, `<key>~<frame>#v` and `<key>~<frame>+<form>#v` (four seeds a slope form) from `mod-menu.json`, and
   `xa_atl_wall~<len>m+<hgt>m+<fin>#0`. `godot/tests/xanadu_lake/atitlan_shots.gd` stands them on a 35 degree hill as a plan would.

## Interiors (2026-12-09)

`XATMOD.interior(H)` (`88ob`) makes each house a kits/interiors set item. Its bodies are:
- the undercroft;
- a flat per storey on a poor or middle house with a roof stair, each reached from its landing by a back door;
- otherwise, the house.

The rooms come from `homeOf`:
- poor: a cottage, and a bedroom or store above;
- middle: living and kitchen, then bedrooms;
- rich: living, kitchen and hall, then a bedroom and a study, with a shop first when the house has a tienda.

The cellar is not planned and stays solid stone. The drawer (`88od`) builds the storeys hollow on the Vernacular's `69e`. The
skins are cut round every opening, a tienda's counter leaves a 0.9 m way in (`88oc`), and `KDOORCUT` counts the doors
(310 of 310 cut). `targets/atitlan/94a` furnishes the rooms from the Xanadu catalog:
- the residence rule: a bed, food and a chest for each household;
- the drawn windows on each room;
- 553 rooms and 3743 pieces on the sheet.

It plans with the drawn plan's `local.` prefix, because the planner seeds from the rooms' ids, then renames every id to the
house's own. A piece standing over an inside stair's well is taken out before the residence audit (the placer can set one
there). On a slope lot, the earth under a house stops at its ground floor, so the undercroft stands in the cut. The as-built
read (`asbuilt/REVIEW.md`) reaches all 1737 rooms. `?interiors=0` turns the interiors off.

## Follow-ups

- `tools/kit_rooms.py` still skips the `xa_atl_*` options: the Godot pack's rooms want wiring now that the interiors exist.
- Godot reads no `floraSockets` yet: a lake town's plan fills them from its biome.
