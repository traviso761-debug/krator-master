# Sekriḍ Crimson Monastery & Victory Shrine — Pause Checkpoint

Paused cleanly on 2026-12-30 to conserve quota while Pher Fairground and The Landing Dockyards finish.

## Verified State on Disk
- `python3 godot/sekrid_monastery/tools/audit_plan.py` -> **25/25 PASS** (incl. strict Lizardman canon: 0 iron/steel, 0 cloth banners, 0 drums; `25/32` lamps; Zero-English-in-3D)
- `/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_plan_test.gd` -> **0 faults** (8 zones, 32 rooms, 46 links)
- `/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_sim_test.gd` -> **18/18 PASS** (`64/64` MPFB2 outfits/clips, 0 `KMover` catchups, unarmed Crimson monks, askari outside precinct, `KQuestFlags` neg+pos PASS)
- `/tmp/godot --headless --path godot --script res://tests/sekrid_monastery_walk_test.gd` -> **9/10 PASS** (`leaks=0`, `32/32` flooded, `holes=0`, `insides=0`, 19 gadgets + 3 links PASS; **remaining item:** `look_audit_backs_zero: backs=22` on `M_sk_crimson` / `M_sk_oxblood` in `victory_dukhang` from the mid-edit `sk_kit.gd` change right before pause)
- `python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/sk_tris` -> **6/8 zones = 0 pairs**; **remaining items:** 1 pair in `wadi_memorial_crypt` (`M_sk_basalt_d / M_sk_bronze_c` at `(-21.75, 1.04, -21.14)`) and 1 pair in `wadi_pilgrim_gate` (`@MeshInstance3D@31 / @32` at `(129.36, 10.00, -224.97)`).

## Exact Next Steps to Resume & Finish
1. Fix the `backs=22` regression in `sk_kit.gd` / `sk_z_victory_dukhang.gd` and the 2 coplanar pairs in `wadi_memorial_crypt` & `wadi_pilgrim_gate` so all 5 automated gates hit 100% PASS (`0` pairs).
2. Re-render the 20-shot suite (`960x540`, `--no-gi`, under `flock /tmp/krator-godot-render.lock`; Round-2 batch JSONs prepared in `/tmp/sk_shots_r2_p1.json` & `p2.json`).
3. Run fresh blind `research` critic iteration(s) until `VERDICT: PASS` (`0` P0s, all 3 scores `>= 8.0`).
4. Publish final PNGs to `<artifact_dir>/sk_shots/`, write `sekrid_monastery_gallery.md` + `godot/sekrid_monastery/README.md`, remove `/tmp/sk_*`, and remove this `PAUSE_STATUS.md`.
