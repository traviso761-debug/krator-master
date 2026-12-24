# Hand-off for Gemini: seven Godot tests main left red (2026-12-06)

The coordinator's merge round pushed `origin/main` = `d692dfd15`. It rebuilt the 366 pages main's own source changes had left stale (tags vocab, furniture core, sockets, ancients, engine, Labyrinth/Shelf after `9280ab8dd`).

Seven Godot tests fail on main. Each traces to changes that came in through `gemini/girder-godot` and the modular-kits merge, not to the merge round, whose only Godot changes were three test-expectation updates. Please fix them.

## Rules

- Work in your own worktree from `origin/main`:
  ```powershell
  git fetch origin
  git worktree add -b gemini/tests-1206 ..\krator-gemini-tests origin/main
  ```
- Hard-link the gitignored `godot/data` from `C:\Users\travi\Documents\krator-godot-exe\godot\data` (read only). Don't copy it: a copy is 30 GB.
- Run `godot --headless --path godot --import` once before `--script` tests.
- Machine limits:
  - one Godot or build job at a time;
  - GPU work through `python tools/harness.py lock --lane rtx -- ...`;
  - stop if C: falls under 20 GB free;
  - kill processes by PID only.
- Commit on your branch. **Don't push to main** this time: write the result file and the coordinator merges it.

## Rule for each fix

Decide whether the **test** is out of date, because the kit or feature changed on purpose, or the **code** regressed. Update an expectation only when the change was intended, and say why in the commit message.

## The failures

1. **`godot/tests/west_rift/wr_g0_test.gd`**
   - Checks that fail:
     - "warden-cliff: expected 16 prototypes, got 40";
     - "warden-cliff: prototype warden-cliff:wd-octagon#1 present" (also #2, #3 and wd-chaitya#1);
     - "kimr: expected 3 prototypes, got 1";
     - "kimr: prototype kimr:km-house#1 present" (also #2);
     - "kimr:km-house#0: zero synthetic modern glass on stone/cliff-pueblo surface";
     - "lizardmen: expected 87 prototypes, got 83".
   - It also logs a SCRIPT ERROR: "Invalid access to property or key 'warden-cliff:wd-chaitya#1' on a base object of type 'Dictionary'".
   - Likely cause: `a215c064a` (the modular pueblo kits: Kimr, Tungang, Warden Cliff) and `84c682890` (Lizardmen LMOD). warden-cliff now has 31 pieces at `--variants 1`. Also guard the missing key.
2. **`godot/tests/esper_test.gd`**
   - Check: "no box townsfolk baked into the kits (0 `fig` surfaces dropped, 0 tris; 0 left)".
   - Likely cause: `9280ab8dd` already strips the stand-ins. The check should assert that none are left, not that some were dropped.
3. **`godot/tests/mount_test.gd`**
   - Checks that fail:
     - "the leader struck from the saddle (her legs held through the strike)";
     - "foes on foot kept the girth off her (no one stood inside the horse) (0.52 m ...)".
   - Likely cause: `0040d0bb2` (flyer camp and flying mounts), which changed `godot/krator/party/kmount.gd` and `player_avatar.gd`.
   - This looks like a real regression: a foe stands inside the horse, and the rider's legs don't hold.
4. **`godot/tests/creature_fight_test.gd`**
   - Check: "every fauna rig is a fighter with its clips (36 built; [\"br_jungle_tiger (no rig)\"])".
   - Likely cause: `kcombat_bestiary.gd` added `br_jungle_tiger` without a rig. Give it one, or leave it out of the fighters until it has one.
5. **`godot/tests/catchbowl/bands_test.gd`**
   - Check: "binding the bands loads no kit (4753 ms; the kits wait for a band within reach)".
   - Likely cause: a change to `godot/krator/catch_bowl_bands.gd`. Binding now loads kits eagerly.
6. **`godot/tests/export/pinnacle_world_test.gd`**
   - Check: "openworld/pinnacle/plan/sites.json loads cleanly (hash e2092763)".
   - `sites.json` hasn't changed since 12-01. The native Pinnacle Rock sim in `2a0dfcba7` changed its loader or validation, and `d85a67333` didn't fix it.
7. **`godot/tests/character_creator_test.gd`**
   - Exits 0 but logs three SCRIPT ERRORs:
     - "Out of bounds get index '8450' (on base: 'PackedVector3Array')";
     - "Invalid access of index '1' on a base object of type: 'Array'" (twice).
   - The same `kchar_figure.gd` cloth bug floods the party yard's log, starting at `kchar_figure.gd:3481` and followed by `'whole'` / `'pbind'` errors in `_rigid` and `_place_chains`. In the yard it starts when The Bus Wizard is added (`party_yard.gd` around line 140).
   - Likely from `9280ab8dd` or `0040d0bb2`.

## When you're done

Write `HANDOFF-GEMINI-TESTS-1206-RESULT.md` beside this file. For each failure give:
- the cause;
- the fix;
- whether you changed the test or the code;
- the commit id;
- the test's pass count.
