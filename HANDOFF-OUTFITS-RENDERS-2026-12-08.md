# Handoff: owed outfit and character work, and GPU renders (2026-12-08)

The branch `claude/sharp-gates-npovsl` was merged into `main` on 2026-12-08. That branch covered:
- the gold economy, its props and stations
- the Kōlḍ-Lōḍ gold-mine scene
- the gold rooms
- the raid chase
- the tents
- the lacquer and moonglass colours
- the March posts' cataphracts and guns

What is left needs one of two things the cloud container does not have:
- **the MakeHuman body pieces and Blender:** both are built locally and gitignored (`godot/data/characters/pieces/`);
- **a real GPU for renders:** llvmpipe takes 8 to 28 minutes a shot, and the longer views time out at 6000 s.

Run these on the owner's machine. GPU work goes on a lane (`tools/harness.py lock`, `KRATOR_GPU_LANE`).

## 1. Outfits and characters (need the body pieces, and Blender)

1. **The 42 Xanadu guild, craft and office outfits.** The tiers are in `peoples.json` with fallback garments. The native
   garments are not compiled yet. The steps are in the header of
   `godot/tools/godot_native_garments/xanadu_guilds_native.py`:
   ```
   python3 core/charactermodels/tools/make_mpfb.py male <export dir>   # and female, if the pieces are missing
   python3 godot/tools/sync_core.py
   python3 godot/tools/godot_native_garments/xanadu_guilds_native.py --peoples
   python3 godot/tools/sync_core.py --check
   python3 -u godot/tools/godot_native_garments/xanadu_guilds_native.py
   python3 godot/tools/godot_native_garments/merge_native_overlay.py
   python3 tools/harness.py lock -- godot --path godot --resolution 1776x888 --script res://tests/character/hero_turnaround.gd
   ```
2. **The Lizardmen raid tiers `raid_drover` and `tunnel_sapper`.**
   - Done: they are in both `peoples.json` twins and in `golden-mpfb.json`, and `godot/krator/raid_party.gd` uses them.
   - Owed: they are dressed from existing Lizardmen garments, and `lizardmen_native.py` has no native pieces for them yet.
     Compile them when the Lizardmen set is next rebuilt.
   - Then: `kchar_test`, `godot/tools/war_activities.py --check`, `raid_party_test.gd`.
3. **Kōlḍ-Lōḍ's miners.**
   - Done: `godot/koldlod.gd` `_spawn_crowd` plans 28 people (24 miners, 4 Golden Tears guards). The plan is handed to
     the crowd only when `godot/data/characters/pieces/mpfb_male` and `mpfb_female` exist.
   - Check: with the pieces present, run `godot/tests/koldlod_test.gd` and shoot the camp.
   - Still owed: nothing sends the miners to the seven stations' operator spots (whim, battery, arrastra, rocker,
     long tom and the rest). They walk between the bunkhouse and the lot fronts. Wire the crowd to the stations'
     operator anchors (all seven are on the ground, which the test checks).
4. **`godot/tests/mount_test.gd`** fails 5 of 17 here only because the body pieces are missing (KCharFigure gets null
   figures). Rerun it with the pieces present. It should pass; if it does not, that is a real bug.
5. **The Tears raid demo** (`godot/data/sim/tears_raid_demo.json`) is exported, but no scene draws it yet.

## 2. GPU renders (look at each one; llvmpipe could not finish them)

| What | Command | Look for |
|---|---|---|
| The two gold-station views that timed out | `godot/tests/xanadu_gold_stations_scene_shots.gd --only=erewhon_goldwork`, then `--only=qiblai_gilders_scaffold`, one per run | each station framed and lit; the scaffold on its ground |
| The March posts after the gun move and the picket | `godot/tests/rift_war_posts_shots.gd` (10 views) | march-west's gun in the -6.3 crenel, clear of the gate pavilion's eave; the cataphract lines at march-west, march-south and Strongwall; the march-south and Strongwall guns in their crenels |
| The gun limber's horse pair | `godot/tests/rift_war_fauna_shots.gd --only=limber_horse` | two horses abreast on the pole, the pole tip between them |
| Kōlḍ-Lōḍ | `godot/tests/koldlod_shots.gd --only=adit_mouth,mill_launder,stamp_mill,stream_bank,station_whim_hoist,station_battery_arrastra,station_rocker_long_tom` | adits at the foot of the rock with no beige block; the launder low over the terrace (tallest trestle 3.85 m); the stream's banks on the 1.6 m ground. The battery/arrastra and rocker/long-tom views are small and washed out: tighten their framing |
| Moonglass glow | the trade-goods sheet for `moonglass_pane_crate.glb` and the guild stations' light bowls | the emissive glow reads; the panes are not dark grey |
| The Violet Storm's lacquer | the Tempest archery station (`tempest_archery`) and `xg_strongwall_assay_furnace` | violet, not magenta |

The station shot scripts (`xanadu_gold_stations_scene_shots.gd`, the Gihon mint view) do not hide the HUD. Hide it
when you next touch them. The Gihon mint view does not clearly frame the rolling mill.

## 3. Smaller open items carried over

- **The Godot tents kit pack** was not regenerated after the tents' dress fixes. Run `tools/kit_pack.py` for
  `kits/tents`.
- **T5 trade-goods builder drift:** `trade_goods_t5.py` changed the moonglass crate's wood. Check the crate against
  its last good shot.
- **The lightwall kiln's moonglass** has no emission yet.
- **`kits/lizardmen`'s `lacq` row** still keeps 0.1 of the red lacquer set. Drop it to 0 once `wood.lacquer.black`
  is delivered (`core/materials/PROMPTS-NEEDED.md` section 97).
- **Kōlḍ-Lōḍ's mine heads:** each lot without walkable rooms gets one solid footprint box collider, so each mine head
  is a 9 m solid box over its rails. This predates the branch.
- **An owner question, not answered:** should the Hookfleet and the Ring Sea pirates be catalog cultures of their own?
  For now the tents dress them as `islander` (guild Hookfleet) and `post-apoc` (guild Ring Sea Pirates). Making them
  cultures reaches about 503 builds.
