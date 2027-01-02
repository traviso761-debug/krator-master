# Sekriḍ Crimson Monastery & Victory Shrine (Godot 4.7.2)

A Lizardman monastery on Sekriḍ's temple bench above Lower Lake Qiblai. It keeps the memory of the 800 BP
victory and watches the Rift by heliograph. Scene: `res://sekrid_crimson_monastery.tscn` (script
`godot/sekrid_crimson_monastery.gd`). Built on the Sanctum toolchain (`sanctum/sn_kit.gd`, `sn_things.gd`,
`WalkAudit`, `LookAudit`), which it reads in place and does not change.

**Canon (enforced by `tools/audit_plan.py`):** zero iron or steel, zero cloth banners/flags/tapestries, zero drums
in `trophy_reliquary` and Lizardman props. Materials are Shang-style cast bronze, basalt and nephrite, cinnabar
lacquer, bone and carapace. Crimson Order monks are strictly unarmed; Askari garrison riders stay outside the
monastic precinct. Zero English prose in 3D geometry (plaques use pure numerals, syllabary, and *leiwen*).

## Layout
8 zones, 32 rooms, 46 links, 19 interactive gadgets, 3 cross-zone links, 88 materials, 25/25 active lamp budget
(Forward+ cap 32), levels `-3.4 / 0.0 / +1.8 / +2.4 / +7.2 / +14.8 m`. Each zone is one `sk_z_<zone>.gd`:

| Zone | What |
|---|---|
| `wadi_pilgrim_gate` | Lake approach, wadi chorten, Askari dispatch post (outside the unarmed precinct), Rayed-Eye pishtaq stair, badgir hospice, exterior scenery (Lake Qiblai, faceted basalt/sandstone wadi crags, east volcano and its stepped head-house bastion) |
| `open_kora_court` | Rayed-Eye inlaid quadrangle and marble fountain, watch cloisters, Great Victory prayer-wheel shrine, forecourt porch |
| `victory_dukhang` | Oxblood narthex (3.68× height / 12.9× cross-section compression-release), 16 m crimson assembly hall and split Battlefield Oath-Stone, Flashing Eye apse statue, NW vestibule |
| `trophy_reliquary` | Victory gallery, Shang-bronze *ding* reliquary and vitrines, cracked Deviser acoustic horn directly over the plumb light-chute, locked bronze acoustic archive grille |
| `scriptorium_monastery` | Abbot's tea cloister, speculum mirror polishing workshop (with seated artisan stations), butter-tea kitchen & monastic refectory, upper pilgrim dormitory & badgir wind-catcher |
| `heliograph_belfry` | Coffered timber +14.8 m belfry deck, gimbaled cast-bronze heliograph rig with aligned spyglass, live sunset flash and volcano head-house return signal |
| `rift_bearing_vault` | Subterranean -3.4 m coffered-timber bearing vault beneath Kora Court, 3D Rift relief table with beacon pins, council chambers |
| `wadi_memorial_crypt` | Subterranean -3.4 m Resonant Chime Cistern plumb beneath the Oath-Stone, illuminated perimeter ossuary niches, full-height Proof Vault light-chute & Deviser Compact Chest plumb beneath the acoustic horn |

Shared files: `sk_plan.gd` (rooms, links, and structural data checked by tests), `sk_kit.gd` (adapter over `sn_kit`:
boxes, vertical cylinders, lathes, stair flights, walls with trimmed openings), `sk_mats.gd`, `sk_parts.gd`,
`sk_folk.gd`, `sk_sim_*.gd` (town simulation & schedules), `sk_touch.gd`, `sk_wares.gd`, `sk_words.gd`, `sk_audio.gd`,
`things.json` (named interactables).

`sk_kit.wall(..., under := false)`: pass `true` only for a wall standing over a gap (e.g., the dormitory's east wall
over the stairwell). The underside cap skips floor-level doorways; a wall standing on a floor needs no cap, avoiding
both coplanar overlap with plinths and exposed backfaces across doorways.

## Verification Gates (All 5 Passing)
```bash
python3 godot/sekrid_monastery/tools/audit_plan.py                                         # 25/25 PASS
/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_plan_test.gd      # 0 faults (8 zones, 32 rooms, 46 links)
/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_sim_test.gd       # 18/18 PASS
/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_walk_test.gd      # 10/10 PASS (0 leaks, 32/32 rooms, 29/29 prompts, holes/backs/insides=0)
rm -rf /tmp/sk_tris && mkdir -p /tmp/sk_tris && \
  /tmp/godot --headless --path godot --script res://sekrid_monastery/tools/dump_tris.gd -- --out=/tmp/sk_tris && \
  python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/sk_tris                           # 0 pairs across all 8 zones (284,516 tris)
```

- **Simulation:** 64 unique citizens (`KSimNames`) with `64/64` MPFB2 post-override outfits and pose clips verified on
  `KratorSimCrowd`, `KMover`/`KTownWalk` (`0` catch-ups over 7.5 days, `0` route failures), conserved `KMoney` books,
  unarmed Crimson monks (`28/28`), Askari riders strictly outside precinct, and `KQuestFlags` negative + 3 positive
  dialogue/in-world keys.
- **Visual Review:** Fresh blind critic Round 4 (`llvmpipe` software Vulkan `960×540`, `--no-gi`, 20 shots incl. N–S
  and E–W section cuts) — **VERDICT: PASS** (`Architect 8.9 / Game Designer 8.7 / Atmosphere 8.6`, `0 P0`, `0 P1-MAJOR`).
- **Batch Shots:** `--shot-batch=<json>` on `res://sekrid_crimson_monastery.tscn` (entries: `out`, `eye`, `at`, `fov`,
  `hour`, `day`, `zone`, toggles). Serialize Vulkan renders with `flock /tmp/krator-godot-render.lock ...`.

## Known Environment Limits
- Headless verification shots in this VM use `llvmpipe` software Vulkan (`960×540`) with `--no-gi`.
- `godot/data/characters/pieces/` is absent in this VM, so rendered screenshots display the procedural sculpted folk
  fallback (`sk_folk.gd`); MPFB2 outfits and pose clips (`64/64`) are verified in `sekrid_monastery_sim_test.gd`.
- No Meshy API key is configured, so all assets are procedurally constructed in Godot.
