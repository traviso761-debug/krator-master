# The Warden cliff-town kit: the plan (2026-12-05)

The Warden Tribe's buildings (`openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md` section 3): the Hall of Heroes' eastward offshoot,
whose towns hang on the South Rim's risers between stacked benches (Cleft-Town, High-Eave, Vent-Gallery, Sun-Shelf, Spire-Ledge).
The coordinator asked for the seven pieces the scope owes, as a kit.

## Core adoption (written first, as `CLAUDE.md` asks)

Started from `kits/kimr`'s build (the Hall of Heroes' kit, the Wardens' lineage, on core/engine and core/pueblo: the nearest
finished build).

| Need | Module | How |
|---|---|---|
| the building engine (geometry buckets, defs, records, the sheet) | `core/engine` | read in place (`engine.py`) |
| the alcove's rooms (cells, terraces, doors, hatches, ladders, the reach graph, the census) | `core/pueblo` (`KPUEBLO`) | read in place; `WD_ALC.spec` is a `line` spec, the alcove round it the kit's record |
| the kiva's shape and the ladder | `kits/kimr/src/45-km-kiva.js` (`kmKivaRec`, `kmKiva`, `kmRails`) | read in place, never copied: the JS twin of `godot/kimr/km_arch.gd` `round_kiva`, moved there from Kimr's draw fragment so both kits share it |
| randomness | `core/rand` (`KRAND`) | every draw `KRAND.hash(world, a, b, salt)` (`wdU`): the cliff's beds, the overhang |
| neighbours, overlaps | `core/space` | through core/pueblo |
| records | `core/tags` | every def's record, then its parts (`wdRegister`) and the alcove's rooms, plazas and ladders (`KPUEBLO.register`) before the draw. Culture `kimr`, style `warden` until core/tags has a `warden` culture (KNOWN_ISSUES.md) |
| materials | `core/materials/record` | `materials.json` -> `tools/textures/pack.py` -> `tex/`; the three Warden sets generated 2026-12-05 (below) |
| host shell, sky | `core/host`, `core/atmos/placeholder` | as every kit on the engine |
| doors | `core/door` | the engine's `36o-open.js` needs it; every def declares its way in with `door()` |
| furniture | `core/furnish` | the engine's pass (generic bundle); no catalog pieces yet |
| walk | `core/walk` | not yet: the galleries, bridges and terraces want a walker's strips (next) |
| city, hamlet | `core/city`, `core/hamlet` | no: these are pieces; a Warden town places them when its station or region does |
| ground | `core/drawn` | no: the sheet stands on the engine's flat ground; the cliffs are the pieces' own records |

`tools/check_core_use.py` passes (2026-12-05).

## The pieces (all built, 2026-12-05)

| Def | Scope name | What | Variants |
|---|---|---|---|
| `wd-octagon` | `wd_octagonal_platform` | the eight-sided covered platform on its plinth and stair; red-stained cedar columns on pot bases, carved corbels, pale balustrades, the low ochre roof with verdigris ridges and a kalasha finial | 0 everyday, shingles; 1 civic, glazed tile; 2 civic, two roofs and the lantern; 3 everyday, two roofs |
| `wd-chaitya` | `wd_chaitya_portal` | the horseshoe arch cut back to its timber screen and sun window, soffit ribs, pillared threshold, balcony, gavaksa friezes; the cave hall, its ribbed vault, pillars, a stupa | 0 great, 1 lesser |
| `wd-alcove` | `wd_alcove_pueblo` | core/pueblo rooms three storeys under a stepped overhang, T-doors, hatches, ladders, vigas | 0 four cells, 1 six |
| `wd-kiva` | `wd_cliff_kiva` | the Hall's round kiva in sandstone with an ochre-plastered dome, its back in a niche of the riser; forecourt, parapet, ventilator | 0 clan (r 4.2), 1 great (r 6.2) |
| `wd-gallery` | `wd_stilt_gallery` | the plank walk on struts and stilts, rail and lattice, rock-cut door, ladder; a shingle lean-to on the longer | 0 14 m, 1 20 m |
| `wd-bridge` | `wd_suspension_bridge` | planks on two footropes, handropes up to gate frames, hangers, abutments, anchor stones | 0 24 m, 1 36 m |
| `wd-hoist` | `wd_hoist_derrick` | A-frame and boom over the lip, two sheaves, load and counterweight baskets, windlass and lean-to | 0 11 m riser, 1 16 m |

## Textures

The three sets the scope names were generated on Meshy on 2026-12-05 (`core/materials/PROMPTS-archived.md` section 93) and are
wired (`materials.json`): `tileG` is `roof.warden.ochre_glazed_tile`, `sand` is `wall.warden.carved_chaitya_sandstone`, `lacq` is
`wood.warden.lacquer_cedar_eave`. The cliff is
`rock.sandstone.red` (natural beds; `rock.sandstone.bedded.red` read as brickwork at a riser's size).

## Next

1. **A Godot twin** of each piece on `KBuild` (`godot/kimr/km_arch.gd`'s pattern): the scope's build plan is Godot's, with
   `KratorCliffLift` behind the hoist.
2. **The owner's eye** on the platform's look (the first take was too Chinese; it is now lower, slightly domed, with corbels and a
   pot finial) and on the kiva's dome (round_kiva's shallow corbelled cone, plastered).
3. **core/walk** on the galleries, bridges, terraces and ladders.
4. **A `kit_bundle.py`** (as `kits/kimr`'s `KMK`) when a region places the pieces, and the `warden` culture in core/tags at the
   next all-builds rebuild.
5. **Cliffs that are the world's**: like Kimr's `o.rock`, a `drawn: false` option so a region's own riser stands in for the kit's.
