# Ruinsgate: the Bowl's ruined arcology on the wall's flank, native Godot (plan, 2026-12-21)

Session 3 of the owner's Greater Xanadu wave (`openworld/xanadu-sphere/PLAN-GX-SETTLEMENTS.md`). **Ruinsgate replaces
Parabola** at the Bowl arcology's pin (`scyeauyek7`, px 970,1186), keeping its id. The name and its form come from
`openworld/LEY-LINES-SCOPE.md` (LEY-2, the Ausari-Trans-Bowl-Rift chord: "severed Ruinsgate (Arckibuz d=2) blew its core",
and the `mg_ruinsgate_overlook` megalith at 972,1184). The census and the site's blueprint are Parabola's
(`openworld/catch-bowl/PLAN-BLUEPRINTS.md` section 7; `core/region/data/bowl-tune.js`, 450 people). **No sim layer** in
this pass.

## 1. What Ruinsgate is, and the owner's call on its form (asked 2026-12-21)

Two readings; section 8 records the owner's answer.

- **A. A second Arckibuz, severed (the ley-line record; the default).** Soleri's Arckibuz (`kits/ancients/targets/arckibuz`)
  as Eidolon's sister on the same Trans-Bowl highway, whose core blew when LEY-2 was severed: a new decay state **d=2**
  (the kit has 0 intact, 1 ruined, 3 refurbished): the NE reservoir tower and the housing crown's east half fallen into
  the pit, the council neck split, the shell burnt and cracked, the tent canopies gone, the gardens dry scrub; heaps of
  rubble (Godot's `KDestructHeap`) in the pit and down the bench. Inhabited in its sound west half. The Parabola dish
  is retired to an unplaced kit target, as Arcbeam's was (its notes marked superseded).
- **B. Parabola renamed.** The solar-furnace dish (`parabola.glb`, already on the host ground) keeps its form and its
  owner's answers of 2026-11-11, under the name Ruinsgate.

## 2. What carries over from Parabola (either reading)

From `kits/ancients/targets/parabola/NOTES.md` (the owner's answers 2026-11-11) and the blueprint:

- **the people**: an Iziz inhabited ruin of **450**: divers and salvagers 180 (alloy and cells, `salvageYears: 60`), the
  Iziz post and the water board 60, muster hands 80, families 130;
- **the Izani customs post and the caravanserai** where the Izani road from Mantis ends (owner, 2026-11-11: keep them):
  in reading A in the pit's south vaults and the Shelter, the arcology's own customs vault (Eidolon's twin);
- **the windward west is the side that fell** (owner, 2026-11-11): in reading A the core's blast threw the east half
  down, and the west wind has since drifted sand over the pit's west ledges;
- **the rain lake**: water held in the ruin (in A, the silted pit floor and the cascade cistern; 6 m of rain water, the
  only standing fresh water for a day's march), and the **catchment cisterns upslope** the tune's 200,000 l a day needs
  (about 0.6 km2 at 40 % capture on 314 mm);
- **the wild orchard and meadow** in the mild climate, on the dry gardens and the cracked terraces;
- **the north portal of the Parabola-Stair bore** and the Rift line's possible station 13, the Godsgate way's start;
- **the muster at the flank's foot**, 18 km NNE at -662 m (the blueprint's proposal; the nearest gentle ground): a
  `core/camp` halt with its own cistern on the Eidolon road, Ruinsgate's second place cluster.

## 3. The site (`PLAN-BLUEPRINTS.md` section 7)

| | |
|---|---|
| Pin | px **970,1186**, 1,716 m, 1.29 atm, BSk 314 mm; warm month 26 C, cold 4 C |
| Lie | **181 m/km falling N**, on the SE outer wall's north flank; no gentle ground within 18 km |
| Water | none within 43 km |
| Roads | all leave E and ENE: the road to Eidolon (bearing 63), the Izani road to Mantis (90), the possible Rift line (90) |
| Defence | the strongest site in the Bowl by position: approachable only along the flank from the east |
| Hazards | rockfall on the whole flank; an 88 km2 gully drains through the pin's cell |

**The bench.** A level terrace cut into the flank (the blueprint's `bench`, ported to the ground bake with its cut-and-fill
check): in reading A about 560 x 520 m at the arcology's rim datum, the pit cut into it (228 x 228 m, 27.8 m deep), the
cut's back wall up to about 100 m high on the south, the fill's toe on the north; the frame's origin is the arcology's
centre on the bench.

## 4. The layout (records in `settlements/ruinsgate/src/40-rg-site.js`)

A single complex, not a `core/city` town: the plan is records, the drawing decides nothing (Parabola's rule). On the bench:
the severed arcology (reading A), the post and the serai in the pit, **the divers' camp** at the bore's portal on the
bench's east end (a `core/camp` pitch from the `tents` pack, `post-apoc` dress), **the water board's cisterns** on the cut
slope above (terraced catchments and covered tanks), the **highway's start** E on the road's graded line, the ley-line
**overlook megalith** stack (`mg_ruinsgate_overlook`, three labyrinth-relief cubes, from Godot's `KMegalith`). The
muster's halt at the foot, 18 km NNE.

## 5. The Godot build

| Layer | Where |
|---|---|
| Ground | `settlements/ruinsgate/tools/bake_ground.py` -> `godot/data/ruinsgate/`: the flank bicubic, **the bench** cut and filled (its volumes balanced and checked), the pit, the cistern terraces, the track up the flank; near 4 m +-2,400 m, mid 32 m +-9,600 m |
| The arcology (A) | the kit's Arckibuz exported at d=1 (`openworld/catch-bowl/tools/export_assets_godot.py`'s path, `godot/data/ruinsgate/arckibuz_d1.glb`) and severed further in Godot (`godot/ruinsgate/rg_sever.gd`): the east crown's parts dropped as wrecks seated on the ground (`core/ruins`' no-float rule ported), their masonry into `KDestructHeap` mounds, burn and crack overlays. As built: the d=3 export (`godot/data/catch-bowl/arcologies/arckibuz.glb`, the only one Godot holds). A wreck breaks into 7 m fragments (344), each turned and seated on its own: the first shots showed whole 22 m bins tilted as one, reading as glass slabs. Any glass in a wreck shatters (none was found among the fallen bins). A triangle with an edge over 16 m breaks to rubble rather than standing as a spike (409). The export's instanced parts (windows, shutters, smoked glass: 28 MultiMeshes, 5,524 instances) are severed by the same rule, instance by instance; a headless run's dummy renderer keeps no MultiMesh data, so that cut is checked in a GPU run's log. Above the cut, a small piece (under 12 m2) with no standing slab within 6 m under it comes down too (the shots showed panes floating by the line) |
| Camp, post, cisterns | `godot/ruinsgate/rg_site.gd` from the records; the `tents`, `post-apoc` and `iziz-vernacular` subset packs |
| Scene | `godot/ruinsgate.tscn`, `godot/ruinsgate.gd` (extends `esper.gd`) |
| Test | `godot/tests/ruinsgate_test.gd`: data present; the bench level and its cut-and-fill within 10 %; the arcology on the bench, its pit floor at the pit's datum; no wreck floating (every wreck's lowest points within 0.3 m of the ground or a heap); census 450; the camp and post placed; a walker from the highway onto the bench; no Label3D |
| Shots | one batch: the ruin from the Bowl (N), the bench and the blown core, the pit and the serai, the divers' camp at the portal, the cisterns, dusk |

## 6. Parabola

Marked superseded in `kits/ancients/targets/parabola/NOTES.md` once the owner answers (reading A: the dish stays an
unplaced kit target; reading B: the notes stand under the new name). The scale model's record keeps id `scyeauyek7`; its
name changes to Ruinsgate in a records-only model edit (session 1's region carries the pins).

## 7. Open beyond the batch

- The bore's north portal is not in `net51.json` (only the "possible" Rift line): drawn as a portal setpiece, unrouted.

## 8. The owner's answers

**The owner, 2026-12-21: reading A, "Severed Arckibuz".** Ruinsgate is a second Arckibuz whose core blew (a new decay
state d=2), cut into a bench on the flank; the 450 live in its sound west half; the Parabola dish is retired to an
unplaced kit target and `kits/ancients/targets/parabola/NOTES.md` is marked superseded. Everything in section 2 carries
over.
