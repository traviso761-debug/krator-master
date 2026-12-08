# Hub 02 and the Ancient Mines — notes

Target `hub02` (`dist/hub02.html`): two places on the map, joined by the Line's tunnels, both **burnt out**. The owner
asked (2026-12-08) for "a completely destroyed and burnt out version for Hub 02 and the Ancient Mines"; Hub 02 is a
robot hub like Hub 01, destroyed.

Both are drawn by Hub 01's builder (`src/8aq-hub01.js`, `buildHub01(scene,gx,gz,d,opt)`) at **d = 2, burnt out**, with
Hub 01's robot hamlets (`targets/hub01/8aq7`, `8aq8`, read in place through `build.py` `TARGET_READS['hub02']`) burnt
with them. No new builder: the burnt state and the mines are branches of the one builder, so a fix to Hub 01 reaches
both. Hub 01's own page is unchanged: its two sites (d 0 and 1) draw the same geometry, instances and colours as before
the branches went in (checked in the page: every mesh's vertex count, the position, instance-matrix and
instance-colour sums match the page at 5c4f826a7).

| site | x | `opt` | seed |
|---|---|---|---|
| Hub 02 | -2600 (`ROWS.hub02.t`) | `name:'Hub 02', key:2, mark:2` (the hub's mark carries "02") | 12302 |
| The Ancient Mines | +2600 (`ROWS.mines.t`) | `name:'The Ancient Mines', key:3, mark:0` (no hub's mark), `mines:true` | 12303 |

`opt.key` is the `HB_SITE` slot and the hamlets' stream key (`C.dk`), so the two burnt sites draw different nodes;
`opt.pre` and `opt.tag` name their core/tags records (`hub02/burnt/...`, `mines/burnt/...`, set `KTAGS.hub02`, build
`ancients-hub02`). Presets: `91z-views.js`, derived from `HB_SITE[2]` and `HB_SITE[3]`.

## Burnt out (d = 2)

- **The tower** broke at 150 m: a ragged stub (each face's panels cut at random heights, bent beams), its top floor
  black, a heap on it. The three upper setbacks lie across the benches to the south-west, north-east and south-east;
  the mast and its dark eye lie on the pit floor. No decks at 210 or 390; every works block above 146 m is gone, 70 %
  of the rest fell (heaps on the podium). No cold slits: nothing runs.
- **The stacks** all fell, each broken in two across the benches.
- **Ties**: every other buttress leg broken (a stub and a heap), one low gallery down, five of six bridges fallen
  (one patchy), every other gatehouse a heap, 60 % of the collar fallen.
- **Arms**: the conveyor gallery broken in seven places; the mill hall roofless, gutted; every silo broken; half the
  pipe bents empty, every tank holed, one sphere down; the domes holed; the trench's girders mostly fallen; all three
  hangars open, the Stalkers' ranks charred hulls toppled where they stood; one headframe of the north-west mine down
  across its winder house.
- **Machines**: burnt-out trucks (`husk`) on the ring road, the ramps, the dump and at the portal.
- **Materials** (`hbBurntMats()`, made only when a burnt site is built): soot on the panels (`hbSoot`: plumes over the
  windows, char, bare patches), heat-tinted metal, charred cladding, black ledges, roads, decks and roofs, cold slag on
  the pit floor, smoke-blackened rock, black doorways (`VOID`). The ground round the works is scorched (vertex colour).
  The page's lights are strong and colours are linear: a burnt tint has to be far darker than it looks in a picker
  (0x0e0c0b for the ledges).
- **The hamlets** (8aq8 `C.bd`): about two thirds of the buildings fell in, the relay masts and overseers among them
  (half), every eye and slit dark, the haulers and crawlers charred husks where they stopped (drawn once into the
  kit's sets: no live slots, no economy). The worker robots lie dead where they worked (below).
- **The dead worker robots** (`91x-hub02-dead.js`): the real robot, core/charactermodels's `mod_robot_hub_ruin` frame
  on the man's skeleton (`build.py` `KCHAR_TARGETS['hub02']`, sidecars in `dist/hub02-kchar/`), at the hamlets'
  workers' places (8aq8 `out.dead`) and round the hub (`HB_SITE[k].dead`: the ring road, the concentrator's yard, the
  pit floor; the Mines' apron). Four ways of lying, the last frame of `dead`, `die`, `ual_death` and `knock_down`
  (`dead` starts kneeling), one each by a fixed hash; each baked at two tiers (5 cm, and 1 cm inside 60 m), sat on the
  ground by its lowest point, charred by a dark multiplier on the frame's colours, no eye glow. 267 on the page, baked
  in about 2.5 s; `window._hbDead` reports. Without the figures (a page with no core/charactermodels) 8aq8 draws the
  old box-and-pod hulls in their place.

## The Ancient Mines (`opt.mines`)

The same pit and the same valley, but the pit was the work: no tower, no bridges, no collar, no pipeline or tank farm,
no trench or domes, no hangars. The pit floor is drowned (the pumps stopped): black water over the lowest bench's foot,
rubble standing out of it. Seven shaft headframes stand round the rim on the apron, each with its winder house; burnt,
four of them fell, three into the pit. The conveyor gallery and the concentrator, the north-west shafts, the dump and
the tailings pond, the Line's tunnel portal and the road west are as at Hub 02.

## Open

- The dead robots are all one body and one finish; the burnt frames are not deformed or missing parts.
- No smoke, embers or night glow: burnt out means cold. A still-smouldering variant would be a d of its own.
- The mines' headframes are generic steel A-frames; the Mines' own lore (what was dug, by whom) is not written yet,
  and the pit's resource deposits are Hub 01's three nodes' (kits/resources), not the Mines' own ore body.
- Verified on SwiftShader (`verify.py dist/hub02.html --assert`); a GPU pass is owed, as for Hub 01.
