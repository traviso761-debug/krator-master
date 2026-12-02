# Tiguantin Viejo — plan

The old town of the Tiguantin, in the cloud forest on the eastern highlands' wet western face, over the buried First
Monastery. About 1,200 people: terrace farmers, herders who keep the clearings open, and the History Monks' licensed dig,
which reaches the monastery's archive through a skylight into the lava tube `tube_lesser_06`.

Sources: `kits/guari/PLAN.md` section 7 (the town and the Guari's culture), `biomes/ehighlands/PLAN-PLATEAU.md` section 6
(the plateau's sites), `tools/scale-model/README.md` edit 43 (the owner: "Move viejo to cloud forest"; the tube's line from
its vent at px 1130,854 over the rim at about 1105,860 down to Viejo, 77 km, 15 x 10 m; `cav_monks_archive` moved here
under a 16 m skylight), and station 7 of the ehighlands plan (`claude/tiguantin-ehighlands`, `biomes/ehighlands/PLAN-STATIONS.md`:
the cloud forest's laurels, tree ferns and wax palms; the fog belt at 2,390-2,570 m).

## The site

Scale model 5.1, px 1093,860 (2 km a pixel): 2,684 m as baked, on the face that falls west from the rim (about 3,670 m, 24 km
east) to the lowlands (1,733 m 2 km west of the pin, under sea level 4 km west). Cfa, 4,000 mm, a mean of 12 C. The town's
ground within 600 m runs 2,540-2,820 m. The fog belt's top lies just under the town: the deck at 2,560 m, the lowest terraces
in its edge.

## Core adoption

Taken, not copied (`README.md`, "CORE MODULES ARE NOT OPTIONAL"):

| Need | Module | How |
|---|---|---|
| The ground | Guari's bake (`settlements/guari/tools/bake_ground.py`) | imported by `tools/bake_ground.py`, which sets the pin, the town's radius and the `SITE` record (its checks, labels and output folder). The bake's megabreccia, streams, lagunas, wet field, climate and rock are Guari's code |
| The ground in Godot | Esper's ground module (`godot/esper/es_ground.gd`) | through Guari's scene, on `godot/data/tiguantin-viejo` |
| The scene | `godot/guari.gd` | `godot/tiguantin_viejo.gd` extends it, overriding the site, the data folder, the deck's height, the sky's air and two hooks (`_make_flora`, `_make_sampler`) |
| The forest | Guari's puna module on Esper's desert module (`godot/guari/gu_puna.gd`), the region's flora (`godot/krator/catch_bowl_flora.gd`) | `godot/tiguantin/tv_forest.gd` overrides its plants only; the exclusion grid, the stones and the far hash are the puna's |
| The sward, the landforms | `krator/biome_testbed_grass.gd`, `krator/biome_testbed_landforms.gd` on Guari's sampler | `godot/tiguantin/tv_sampler.gd`: the lush mode (`oidong`) and the canopy's cover |
| The cloud deck, the weather | `krator/clouddeck.gd`, `krator/atmos_wx_host.gd` | as Guari's scene sets them, the deck at 2,560 m |
| Placement | `core/rand` (KRand cell hashes) | every tree and plant from (seed, cell) |
| The town (V2) | `core/city` (KCITY) on Guari's node pipeline (`settlements/guari/src/40-gu-town.js`, `gu-load.js`, `bake_guari.js`) | Viejo's own `src/` on the same pattern, its records drawn by `godot/guari/gu_town.gd` and the Guari kit's builders (`gu_arch.gd`) |
| The roads out, the hamlets (V2) | `core/world` ROADS, `core/hamlet` | as Guari's G6c |
| The people, props, interiors | the garment session's work (Guari's G3-G5) | not this plan's |

## Stages

- **V1, the ground and the cloud forest.** Done. The bake (`tools/bake_ground.py`; `--check` fails on stale data), the scene
  (`godot/tiguantin_viejo.tscn`), the forest round the eye (an 18 m lattice of trees to 1 km, the understorey to 200 m, the
  herders' clearings on a 380 m field, about a quarter of the face open), the lush sward thinning under the crowns, the deck
  under the town, the wet air. Test: `godot/tests/tiguantin_viejo_test.gd`.
- **V2, the terraced town.** About 1,200 people in the Guari kit's compounds on terraces stepped down the face (the face falls
  about 1 in 7 across the town's ground: the terraces' risers carry the fall, each street on a contour), a small plaza with its
  shrine, the stores, the canals off the face's streams, the road over the rim toward Guari and the hamlets. On `core/city`
  with a contour-street strategy; the pieces from the Guari kit.
- **V3, the skylight and the dig.** The 16 m skylight into `tube_lesser_06` at the town's edge, its parapet, the monks'
  winch camp over it (the headframe, the spoil heap, the licensed dig's tents and store), the shaft's ladders. Needs a hole in
  the ground: Esper's ground module has none. Planned as a discard in the ground shader inside the skylight's ring and a gap
  in its height collision (a ring of volumetric shapes round the shaft), the shaft's walls drawn as rock.
- **V4, the archive's vault and the tube.** The tube's segment under the town (15 x 10 m), the buried monastery's archive
  chamber off it (`godot/krator/kcavern.gd` on KCAVERN), and a **partially excavated Ancient Megalith stone circle**
  (`godot/krator/kmegalith.gd`, `state: "buried"`) half-sunk in the vault's breakdown floor, with timber excavation
  frames around the partly cleared shafts.

## Owed

- **The cloud forest's own plants.** The region's flora has no montane laurel, tree fern, wax palm or epiphyte-laden crown.
  V1 stands the monsoon forest's in for them (`monsoon_canopy` the laurels, `mantis_fig` the strangler figs, `monsoon_palm`
  the wax palms, taller and thinner; `monsoon_fern`, `monsoon_shrub`, `monsoon_forb`, `fallen_log` under them), tinted mossier.
  The ehighlands station 7 plan lists the species to add to the flora module.
- **Fauna.** The scene takes Guari's (llamas on the wet ground, condors); the cloud forest's own (spectacled bear, quetzal,
  hummingbirds) are owed.
