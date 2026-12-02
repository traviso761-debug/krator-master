# Hand-off: Longsong's monastery in the Godot-native valley (2026-12-01)

For the next session (Gemini). Branch `claude/oidong-godot`, not pushed. Read `PLAN-MONASTERY.md` beside this first: it is
the owner's request and the plan (M1 built in part, M2 to M6 to do). This note is the state, what is proved and what is
not, and the traps already found.

## The owner's request

"let's render the monastery itself, give it some polish and implement the nice props gemini made. we can also do some fun
stuff like stick real extraplanar entities in with the procrastinator now. we should first render the monastery itself,
making sure its layout is coherent and fully navigable and readable as a monastery, while simultaneously planning for it to
accommodate the sim layer, embodied implementation".

## What is done (M1)

- **The monastery seated in the valley.** `godot/oidong/ov_monastery.gd` builds the existing Godot case
  (`godot/data/world-oidong-highrift/places/sq80bzd7ep-monastery`, 213 MB, git-ignored glb: hard-link it from
  `krator-integration-2/godot/data/...` if absent) at the Longsong station's seat, called from `godot/oidong.gd`
  `_setup_monastery`. Run: `godot --path godot res://oidong.tscn -- --at=longsong` (`--monastery-views` shoots the case's 25
  named views plus five from the valley; `--no-monastery` leaves it out).
- **Its site in the valley's ground.** `openworld/oidong-highrift/tools/bake_valley.py`, station `longsong`, `monastery`
  (lift 14 m, apron 260 m): the case's own terrain laid into the bake, turned as the case is seated. `ground.json`
  `monastery` carries `{case, ry, y, box}`. Re-baked; the fifteen accepted village sites still hold
  (`valley_places.py` now only checks the accepted record unless `--repick`).
- **Fixed at load** (all in `ov_monastery.gd`): the terrain opened over the Deep Stair and the White Palace's base; the
  ground repainted (the page painted the whole square a pale court); **every door opened** (the case draws each door
  closed, a wooden leaf whose collision was a wall: 819 doors, 4,199 leaf triangles cut); the valley's heightmap collision let
  down inside the box (its 32 m and 160 m maps stood up through the ward's terraces); the rooms' own light on the indoor
  layer; trimesh collision. The walker is 0.30 m in radius in the valley (`oidong.gd` `_narrow_walker`); a walker may go
  under the ground inside the box (`_under_ground_ok`, also in `esper.gd`: off by default).
- **The sim's data exported.** `settlements/longsong/tools/export-godot-sim.js` (node) runs the page's own `40d-ls-sim.js`
  headless and writes `godot/data/oidong-valley/longsong/monastery-sim.json`: the walk graph (8,416 nodes, 15,926 links,
  every node reached from the gate, no room cut off), rooms, 651 beds, the world records (roles, activities, factions,
  orgs). `--check` says whether the file is fresh.
- **The navmesh bake, written, not yet saved.** `ov_monastery.gd` `bake_nav` / `load_nav` / `add_nav` / `path`, and the tool
  `godot/tools/bake_monastery_nav.gd` that bakes and saves the tiles to
  `godot/data/oidong-valley/longsong/monastery-nav/` (LFS `*.res` in `.gitattributes`). **The tool has not been run**: the
  folder does not exist; the scene loads tiles only if it does.

## What is proved, and what is not

- `godot/tests/oidong_test.gd`: the monastery seated (700 rooms), its ground under the case's and meeting it at the edge,
  no wild plant in its grounds, a room lookup, the walk graph whole, and **a real walker from the Great Gate up the avenue,
  the Great Stair and its landings into the hall of pillars (84 links, 470 m)**. The three other routes and a 58-room sample
  are printed as INFO, not asserted (see below). The last full run of this test was before those two lines became INFO;
  run it first (it takes about 8 minutes: `godot --headless --path godot --script res://tests/oidong_test.gd`).
- **Navigability on a navmesh** (the scratch run, `_mon_nav.gd`, kept out of the repo): tiled bake, 20 tiles, 0.125 m cells,
  0.25 m agent: **320 of 698 rooms reached from the Great Gate**; every storey's stairs reached; the whole Great Stair climbs
  to the rock's top. The rooms not reached are behind 0.9 m doors (the monks' cells: 548 such doors lead to unreached rooms).
  At 0.1 m cells and a 0.2 m agent (the settings now in `ov_monastery.gd` `NAV`): 200,000 polygons, baked in 43 s, the map
  synced in 132 s, **393 of 698 rooms reached**; the cells of the White Palace's middle storeys stay cut off (wp.k1 78,
  wp.k2 86, wp.k3 86 rooms; wp.k0 and wp.k4 now nearly all reached), with the base's lower level (8), the gatehouse (7) and
  a few ward rooms. The cells' 0.9 m doors are the likely cause still: look at one in a shot (its frame, its threshold, its
  height) before shrinking the agent further. **First job: run `bake_monastery_nav.gd`, then count the rooms reached** (the scratch script's logic is in
  `ov_monastery.gd path()` plus a loop over `interiors.json` rooms: snap each room's floor centre, query a path from the
  gate at page (0, -7.5, -196), reached if the path ends within 0.6 m). Make that a test of its own.
- **Not proved:** that every room is reachable; the Vault (the Deep Stair's rooms have no doors in `interiors.json`, so their
  leaves were not opened); the interiors' look at noon and at night (the rooms read dark: the walk scene's live lamp pool is
  not ported); the shots after the door, light and ground fixes (the last GPU shots were before them).

## Traps found (each cost a run)

- The page's walk graph is a SIM topology: straight links through door jambs, along stair ends where the landing lies 4 m
  further out, across 57 m of the rock's top through buildings. A physical walker cannot follow it as lines. Use it for the
  plan (room to room) and the navmesh to walk.
- Godot navmesh: one bake of the whole case gives 0 polygons at fine cells (too big): tile it. `border_size` is a margin
  INSIDE the bake box: grow the box by it or tiles do not join. `edge_max_error` must be 1.0 or less for tiles. A tile edge
  across a slope does not join: lay tiles so no edge crosses the Great Stair (x -74..72, z -9.5..8.5 in the case's frame).
  Match the map's cell size and height to the navmesh's. **`map_get_path` searches at most 4,096 polygons and returns a
  partial path silently**: use `NavigationPathQueryParameters3D.path_search_max_polygons = 0`. The map syncs on its own
  thread (45 s for 130,000 polygons): wait by the clock, not by frames.
- The case is in the page's frame; a world point is `Basis(UP, ry) * p + (0, y, 0)` (`to_world` / `to_page`).
- The machine runs short of memory under other sessions; two copies of the case at once may not fit. A full scene load is
  about 45 s.

## Next, in order

1. Run `godot/tools/bake_monastery_nav.gd`; write `tests/oidong_monastery_nav_test.gd` (rooms reached from the gate, the
   Vault, the Great Stair); fix what it finds (the Vault's doors: open them from the page's `P.VAULT_DOORS`, `40-ls-plan.js`).
2. Re-shoot the monastery (`--monastery-views`, RTX lane: `python tools/harness.py lock --lane rtx -- <godot> ...`), judge the
   interiors' light; port `walk.gd`'s lamp pool (`KratorLampPool`) if they read dark.
3. M2 to M5 of `PLAN-MONASTERY.md`: polish, the sim layer on the navmesh, Gemini's hero stations and trailside pieces
   (`krator/hero_station_rig.gd` `WORLD_STATION_PLACEMENTS["longsong"]`), the hand props, and the sealed things round the
   Procrastinator from `kits/extraplanar` (the table there maps each seal to an entity).

Rules that hold: commit on this branch, push nothing; no scale-model change without the owner's yes; ask before any paid
generation (Meshy); GPU runs through `tools/harness.py` lanes; no English text in the 3D world.
