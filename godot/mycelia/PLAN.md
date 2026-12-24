# Mycelia: the Rift as a fungal, glowing forest (Godot; asset pack 3)

The owner's ruling (2026-12-15): a standalone scene and biome of its own, the size of the original Rift station, its
base code cloned off the Rift; Godot first, the other engines follow. `ASSET-PACK-PLANS.md` section 4 is the pack's
plan; this file is the build's. HTML is retired: there is no page and no `biomes/mycelia`.

## What is cloned from the Rift

| From | To | What |
|---|---|---|
| `godot/data/biome-testbed/rift/maze/world.json` (`terrain.grid`) | `mycelia/data/ground.json` | the maze station's 111 x 111 height grid at 4 m (440 m square; slot canyons cut up to 35 m), the ground every station element seats on |
| `godot/rift/rf_alien_flora.gd` section 1 | `mycelia/my_mesh.gd` | the tube, ellipsoid, parasol cap (top and gill surfaces) and hanging veil builders, the winding rule (`_tri`) |
| `godot/rift/rf_station_look.gd` section 4 | `mycelia.gd` | night look: fog with no emission, glow from the plants' own surfaces, short-range lights at the big glowers, spore motes as soft particles |

The Rift's files stay as they are.

## Rules (from `godot/CLAUDE.md` and the biomes reference)

- **Standard materials only** (`StandardMaterial3D`: albedo image times vertex colour, roughness 0.8 to 0.9, an
  emission colour on the glow surfaces). No Krator shader in a species: the pack's gate is that a species looks right in
  any glTF reader. Wind and the glow's pulse come later as optional shaders.
- **A glow mask a species**: every glowing part is its own surface with its own material, so the glow is a surface a
  buyer can switch, recolour or drive; non-glowing parts carry no emission.
- **Five growth stages** (seedling to veteran) for every cap tree; the smaller species are made in three variants.
- **Seated on the drawn ground**: each instance takes the lowest of eight points round its base, sunk by a part of its
  radius; wall species are set on steep cells facing out of the wall.
- **Fog emission 0** at every hour; the night is lit by the giant's skylight (a dim blue key), the glowers, and short
  lights (no shadows, faded with distance) at the largest of them.
- **Seeded by cell**: every placement draws from `KRand.cell(seed, ix, iz)`, never from how many draws came before.
- Colours are written linear (sRGB converted), under AgX.

## Species (first round: 16 in 11 families; the pack wants about 60)

| Family | Species | Where |
|---|---|---|
| Cap trees | `bell_cap_tree` (3 to 7 m), `parasol_cap_tree` (6 to 13 m), `pagoda_cap_tree` (14 to 24 m, tiered) | mesa tops, wide canyon floors |
| Shelf fungi | `shelf_bracket` (a wall cluster), `shelf_stump` (a snag ringed with shelves) | canyon walls; floors |
| Stalk lanterns | `lantern_stalk`, `candle_cluster` | floors, rims |
| Puffballs | `puffball_cluster` | floors |
| Coral and antler | `coral_fungus`, `antler_fungus` | floors, mesa tops |
| Hanging threads | `thread_veil` | rim edges over the canyons |
| Ground mats | `glow_moss_mat`, `cup_cluster`, `mushroom_troop` | everywhere flat |
| Columns | `inkcap_column` | canyon floors |
| Spore vents | `spore_vent` | canyon floors |

### Kin species (M2, first part: 18 ported, 34 in all)

`my_kin.gd` rebuilds the Throne's and the SW Highlands' fungoids in Godot from their species records (shape and
library sets, re-proportioned; not copied code): from the Throne `chalice_parasol`, `gill_parasol`, `stilt_parasol`,
`bone_bell`, `rope_puff_tree`, `lamp_cap`, `gill_coral_tree`, `cage_lantern`, `medusa_cap`, `braid_cap`,
`glow_cluster`, `gold_pins`, `trumpet_cluster`, `teal_cushion`; from the SW Highlands `bead_cone`, `pillar_cap`
(its bulbs glow faintly here, not there), `tube_shrub`, `cushion_sponge`. Each species has a `from` and a `what`.

Groves: two noise fields split the land into four communities (amber, violet, pale, coral); a species keeps 6% of
its chance outside its home, and the test asks that more than 60% of each grove species grow at home.

Ground: mesa tops softened (a 3x3 mean where all nine cells are tops, a level crown for every lone summit) and given
a fine relief; gold mycelium patches by a C2 noise field. The narrow walls between two canyons still read as sharp
crests from a low camera: that is the maze grid itself (4 m cells), to be met by the modular wall tiles in M2.

Layout (owner, 2026-12-16: "more sinuous and spread out"): the middle of the Rift's grid is drawn 1.6 times larger over
the same 440 m and bent by a smooth domain warp (2.2 source cells over 90 m), so the canyons meander and lie further
apart (`my_ground.gd` SPREAD, WARP, WARP_L). Spore vents rose to 17; rim threads fell to about 96 (the walls are
gentler, so fewer rims give the threads a clear drop).

Undergrowth and sward (owner, 2026-12-16): three undergrowth species in `my_under.gd` (37 in all): `hyphal_tuft`
(white hyphae cushions with threads lying out over the ground), `feather_fungus` (knee-high lilac fronds),
`spore_bracken` (olive fronds on the canyon floors, mint-glowing croziers). The mycelial grass is a layer of its own
(`my_grass.gd`, not records): about 127,000 tufts of pale blades on a 0.6 m cell grid, thinned by a lush field into
bare patches, off walls, pools, trunks and mounds; one tuft in eight has glowing lilac tips. Drawn as MultiMeshes in
20 m tiles faded out past 48 m, casting no shadows. The test audits its seating, pools, walls, trunks and determinism.
The scene builds in about 13 s (the sward about 5 s of it).

Cameras: a view stands only where the line to its subject clears the drawn ground and every trunk.

Glow pools are a ground feature: still dark water in the canyon bottoms, faintly lit by the moss round them.

## Steps

- **M1** (this round): the species above with five stages for the cap trees, the ground, placement, the scene with
  its night look and spores, a headless test (every species and stage builds, glow surfaces present, roughness,
  seating, the cell seed), and the gate: five species written to GLB by Godot's own glTF writer and read back with
  standard materials. GPU shots at dusk and at 01:30.
- **M2**: the remaining families to about 60 species (half re-proportioned from the Rift and the other biomes'
  fungoids, half new), two LODs and an impostor for each tree, the modular canyon walls and ground tiles.
- **M3**: the pack export (`tools/pack`: names, lint, fingerprints), the four scenes (a night grove, a canyon floor,
  a canopy of caps, a glow pool) as instance lists, 60 frames a second on the Arc lane, then Unity.
