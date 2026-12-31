# Sekriḍ Crimson Monastery & Victory Shrine (Godot 4.7.2)

A Lizardman monastery on Sekriḍ's temple bench above Lower Lake Qiblai. It keeps the memory of the 800 BP
victory and watches the Rift by heliograph. Scene: `res://sekrid_crimson_monastery.tscn` (script
`godot/sekrid_crimson_monastery.gd`). Built on the Sanctum toolchain (`sanctum/sn_kit.gd`, `sn_things.gd`,
WalkAudit, LookAudit), which it reads in place and does not change.

**Canon (the audit enforces it):** no iron or steel, no cloth banners, no drums. Materials are Shang-style bronze,
basalt and nephrite, lacquer, bone and carapace. No English text in 3D; plaques use the syllabary and *leiwen*.

## Layout
8 zones, 32 rooms, 46 links, levels -3.4 / 0.0 / +1.8 / +2.4 / +7.2 / +14.8 m. Each zone is one `sk_z_<zone>.gd`:

| Zone | What |
|---|---|
| `wadi_pilgrim_gate` | lake approach, wadi chorten, askari dispatch post (outside the unarmed precinct), pishtaq stair, badgir hospice, exterior scenery (lake, crags, the east volcano and its head house) |
| `open_kora_court` | the rayed-eye quadrangle, watch cloisters, great victory prayer-wheel, forecourt porch |
| `victory_dukhang` | oxblood narthex, the 16 m crimson assembly hall and Oath-Stone, Flashing Eye apse, NW vestibule |
| `trophy_reliquary` | victory gallery, the Shang-bronze reliquary, the cracked Deviser horn, the locked acoustic archive |
| `scriptorium_monastery` | abbot's tea cloister, mirror workshop, refectory and kitchen, pilgrim dormitory (upper floor) |
| `heliograph_belfry` | the +14.8 m belfry and its two live heliograph rigs |
| `rift_bearing_vault` | the -3.4 m bearing vault and Rift relief map |
| `wadi_memorial_crypt` | chime cistern, ossuary niches, light chute under the Deviser horn |

Shared files: `sk_plan.gd` (rooms, links, the data the tests check), `sk_kit.gd` (adapter over `sn_kit`:
boxes, vertical cylinders, lathes, stair flights, walls with trimmed openings), `sk_mats.gd`, `sk_parts.gd`,
`sk_folk.gd`, `sk_sim_*.gd` (the town sim), `sk_touch.gd`, `sk_wares.gd`, `sk_words.gd`, `sk_audio.gd`,
`things.json` (named interactables).

`sk_kit.wall(..., under := false)`: pass `true` only for a wall standing over a gap (the dormitory's east wall over
the stairwell wall). The underside cap skips floor-level doorways. A wall that stands on a floor needs no cap: the
cap would be coplanar with plinths and crossing walls, and across a doorway it shows as a back face.

## Run and check
```
python3 godot/sekrid_monastery/tools/audit_plan.py                                         # 25/25
/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_plan_test.gd      # 0 faults
/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_sim_test.gd       # 18/18
/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_walk_test.gd      # 10/10
/tmp/godot --headless --path godot --script res://sekrid_monastery/tools/dump_tris.gd -- --out=/tmp/sk_tris --no-gi
python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/sk_tris                            # 0 pairs, every zone
```
The sim test runs 64 MPFB2 citizens on `KratorSimCrowd` with `KMover`/`KTownWalk` (0 catch-ups over 7.5 days, 0 route
failures), checks that KMoney's books balance, and checks `KQuestFlags`: a generic pilgrim with `flags={}` gets nothing;
three role or in-world keys do get theirs.

Shots: `--shot-batch=<json>` on the scene (entries: `out`, `eye`, `at`, `fov`, `hour`, `day`, `zone`, toggles). Put
every Vulkan render in the queue: `flock /tmp/krator-godot-render.lock ...`.

## Known limits
- Renders in this environment are llvmpipe (software Vulkan) with `--no-gi`.
- `godot/data/characters/pieces` is missing here, so the shots show the sculpted folk fallback (`sk_folk.gd`). The
  sim test checks the MPFB2 outfits and clips.
- No Meshy key is set, so no Meshy props are used.
