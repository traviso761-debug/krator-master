# Handoff: the Eastern Highlands open world (2026-12-03)

`res://ehighlands.tscn` is now `godot/ehighlands_open.gd`, the open world at the settlements' own ground quality. The old 2 km map with box settlements is `res://ehighlands_map.tscn` (`krator/ehighlands_world.gd`); its tests have been pointed at it.

## How it is built
- **Ground bake:** `python biomes/ehighlands/tools/bake_region_ground.py [--box=guari|talei] [--workers=N]` writes `godot/data/ehighlands-ground/`. That folder is generated and gitignored, about 1.5 GB.
  - It runs `settlements/guari/tools/bake_ground.py` (megabreccia blocks, crests, rubble, streams, lagunas, wet ground, per-block climate/rock/bedding) in one absolute frame, origin at scale-model px 1074,888.
  - Output: 16 km tiles at 16 m, a 128 m layer over the whole region, and one priority flood per box.
  - It resumes: tiles already on disk are skipped.
- **Trails bake:** `python biomes/ehighlands/tools/bake_region_trails.py` writes `godot/data/ehighlands-ground/trails.json`. It walks the network's links again over the baked ground (least-cost, inside a 4 km corridor) and puts apachetas on the crests.
- **`godot/krator/eh_region_ground.gd`:** es_ground's vertex channels and shader, streamed round the eye.
  - 9 nested rings, 4 m → 1024 m. The 4 m rubble octave is added at run time.
  - Chunks are built on workers. Each chunk takes per-chunk locals: shared packed-array refcounts were costing 10× in contention.
  - Each settlement's own bake is blended in over its mid ring's outer 1.6 km, so Guari's seat is exactly 3,503.44 m.
  - Also streams collision, lagunas and stream ribbons.
- **`godot/ehighlands_open.gd`** (extends `guari.gd`):
  - Guari's sky, cloud sea, weather, puna plants, sward, crags, fauna and host, all on the region ground.
  - Guari's town is built at load. The other towns (the `TOWNS` table) are built on a worker as the eye comes within 9 km.
  - Region trails, apachetas and megaliths come from `krator/ehighlands_trails.gd`.
  - Sampler: `krator/eh_sampler.gd`. The sward is allowed up to slope 0.45 via `grass_slope_max`, which `biome_testbed_grass.gd` now reads; the default 0.27 is unchanged.
- **Flags:** `--start=<site>|x,z`, `--no-towns`, `--shot-pois=<dir>`, `--shot-only=<words>`.

## Status
- **Committed and pushed** (7ca212e90, c42f793c6, then this commit):
  - the open world for the Guari cluster: 196 tiles, 1,618 lagunas, 3,282 streams, 660 km of trails, 131 apachetas;
  - Airuna murals (exterior only), smithy and town centre;
  - rounded apacheta stones;
  - the texture-wiring audit: 540 → 0 untextured surfaces (`tests/texture_wiring_audit.gd`, `krator/ktex_wire.gd`).
- **This commit:**
  - cairns kept clear of the puna plants and sward (`_exclude`, swapping in a fresh copy of gu_puna's far hash);
  - towns mounted on a worker thread (`_start_town`, `_build_town_job`, `_finish_town`), plus a main-thread `_mount_town` for shot jobs;
  - lagoon and stream ribbons built a few per frame, and trail pieces 3 per frame (both were streaming hitches);
  - chunks inside a single settlement's core take the site's heights directly (faster load);
  - per-step load timing printed as `[ehighlands load] ...`;
  - bake supports `--box`, a low-memory `soften_lm`, memory-mapped hydrology for workers, and a merged `write_index()`.
- **Tests:** `tests/ehighlands_open_test.gd` 14/14 (see the commit message for the run after these changes); guari_test 53/53; the 11 town tests pass.
- **GPU performance** (`tests/openworld_perf_probe.gd`):
  - The open world holds ~59 fps at four spots, with 256–1,269 draws and 2.8–7.6 M tris.
  - Oidong's start runs 16 fps, with 16,560 draws and 11.6 M tris.
  - Load to first frame was 34 s; worst hitch 134 ms, before the hitch fixes above.

## To do next
1. **Finish the Hill Talei box:**
   - Run `python biomes/ehighlands/tools/bake_region_ground.py --box=talei --workers=4`. The hydrology is done (3,339 lagunas, 4,227 streams); 112 of 267 tiles are baked. It resumes and then rewrites `index.json` with both boxes' lagunas and streams.
   - Then re-run `bake_region_trails.py`, which covers the union box.
   - Keep workers ≤ 5: this machine has run out of memory with 14 workers, and with 6 while other agents ran Godot.
2. **Floating origin.** The frame is Guari's seat, so the Hill Talei towns sit 150–300 km out, where float32 vertices step by 1.5–3 cm (jitter).
   - Either make `--start=<site>` choose the frame: set `region.data_dir` to that site's dir, and mount Guari through `TOWNS`. Add a "guari" entry; GuariApacheta only in Guari's frame.
   - Or rebase the world when the eye passes ~20 km from the origin.
3. Hero stations for the mounted towns; Airuna's own megaliths and extras are not mounted in the open world.
4. **Load time:** read the `[ehighlands load]` line. The suspects are the Guari town (~6 s), the fauna pack (~6.6 s) and the ground settle (~8 s).
5. The Jimjam striped awnings are still a procedural two-colour shader (see the audit report).
