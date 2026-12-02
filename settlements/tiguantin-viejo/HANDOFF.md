# Tiguantin Viejo: hand-over (2026-12-02)

Branch `claude/guari-g2` (worktree `.claude/worktrees/strange-feistel-0f833e`), nothing pushed. Read `PLAN.md` here first, then
`biomes/ehighlands/PLAN-STATIONS.md` (station 7, "the Tiguantin cloud-terraces", is Viejo's own station).

## Done

- **V1** (1971d4ef6): Viejo's ground baked by Guari's bake (`tools/bake_ground.py`, `SITE` record), `godot/tiguantin_viejo.tscn/.gd`
  on Guari's scene, a stand-in forest (`godot/tiguantin/tv_forest.gd`: the region's monsoon species, NOT the kit's), the lush sward
  (`tv_sampler.gd`), the deck at 2,560 m. Tests: `godot/tests/tiguantin_viejo_test.gd` 18/18, `guari_test.gd` 41/41.
- **Station 7 onto this branch** (d1c6f915c, 7f7efc98a: cherry-picks from `claude/tiguantin-ehighlands`). GPU verify passes all but the
  known "every packed texture family is sampled".
- **The flora library station** (this commit): `biomes/ehighlands/stations/floralib/` builds `dist/ehighlands-floralib.html`
  (`python tools/build.py biomes/ehighlands --station floralib`). It loads core/world's nursery in place (`84n`, station.json `paths`), gives
  it a one-kit `WORLD_KITS` and a `HOST` stage (`80w-floralib-world.js`), grows every ehighlands species (11) at 4 variants x 2 levels and
  the floor at 2 variants of 10 profiles, and lays them on a SHEET 6 km east of the stage (`94f-floralib-sheet.js`); views "Sheet <key>"
  look down each row. While `FLORALIB.exporting` is set, core/export's items/materials/textures read the sheet alone (keys
  `flora/<0|sp|v|lv or fl|profile|v>/...`, the shape `godot/krator/world_stream.gd` `_ensure_flora_lib` reads).

## Decisions from the owner (2026-12-01/02)

- The care pass for Viejo is **Godot only** (not the Three.js station pages).
- Ehighlands is ported **entirely into the Godot biome showcase** (`godot/biome_testbed.tscn`): a separate session,
  "Port ehighlands into the Godot biome showcase" (`ehighlands-testbed`, its own worktree off this branch), is doing it faithfully.
- **The plants need a quality pass** ("branches look rough here"): the kit's tree and floor builders, `biomes/ehighlands/src/55-biome-ehigh-trees.js`
  and `60-biome-ehigh-floor.js`. The Godot library and the showcase both take their plants from them, so fix them there, once.

## Next, in order

1. **Plant quality pass** in `55`/`60`, judged on the floralib sheet (GPU: `KRATOR_GL=gpu KRATOR_GPU_LANE=rtx python biomes/ehighlands/verify.py
   biomes/ehighlands/dist/ehighlands-floralib.html --all-views --out <dir>`; read every PNG). Seen: limbs are straight cylinders (no taper,
   bend or joint flare: core/biome `31j-core-joint.js` has `BIO.flareJoin`), crowns are a few sparse leaf clumps, the beech's "combed"
   tiers read as horizontal poles, the firs are thin, floor ferns are loose single cards on bare ground. Species 7 laurel, 8 treefern, 9 fir,
   10 beech, 4 ragbark matter most for Viejo. After it, rebuild every ehighlands page (`--station` each) and tell the showcase session.
2. **Export the library**: write `godot/tools/export_flora_lib.py` on the pattern of `openworld/oidong-highrift/tools/godot_case.py`
   `_export_flora_lib_async` (open the page with `harness.open_page`, `inject_export`, set `FLORALIB.exporting=true`, `EXPORT.world({box:
   FLORALIB.exportBox(), sections:['items','materials','textures']})`, `EXPORT.glb`, write `world.json`, `world.glb`, `protos.json` from
   `FLORALIB.doc()`, copy the library packs) to `godot/data/flora-lib/ehighlands/`. Not yet run: the export path is untested.
3. **Viejo's forest on the kit's species**: replace `tv_forest.gd`'s stand-ins with the library (load it as `world_stream.gd`
   `_ensure_flora_lib` does: `KratorWorld.build(world.json)`, items named `flora/<key>/...`), scattered by KRand on station 7's fields
   (forest: laurels + tree ferns; mixed: beeches; taiga: firs in the mist; gully: ragbarks).
4. **Viejo's ground from station 7's land** (its terraces, the burial sheet, the gully, the spur, the tube and skylight records):
   sample `terrainH` and the fields from the station page into the Esper ground format, fixing its ruled-straight forms Godot-side.
5. **V2, the terraced town** (~1,200) on that land (`PLAN.md` stage V2; Guari's pipeline: `settlements/guari/src/40-gu-town.js`,
   core/city; `core/city/37-city-hillside.js` is the hillside strategy to try for contour streets), then V3 (skylight, dig), V4 (vault).

## Known

- `sky.preset["air"]["fogDensity"]` is a no-op (the sky reads top-level `fogDensity`); `guari.gd` and `tiguantin_viejo.gd` set the dead key.
- The floralib page fails `registered-volumes-non-empty` (88 empty volumes: the cushions registered by the stage's own build on a 600 m
  stage); it is an export tool, not a place, but fix or exempt it before the all-builds checks. No `PORT-BASELINE.json` entry yet.
- Station 2 (`face`) adds slot-gorge falls, sag ponds and the cloud bank; same species as 7.
