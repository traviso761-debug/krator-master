# Brief for sub-session 06 (dev/game toggle, party, combat)

Written 2026-12-03 by the master. Start it from branch `claude/xanadu-sphere-master-599cdb` (a8c4131e3 or later) in its own worktree,
branch slug `xs06-game-mode`, title "Xanadu sphere 06: dev/game toggle, party, combat", context fresh.

## Background

You are sub-session 06 of the Xanadu sphere master (Claude session `local_c6d0c1ee-6693-4d83-9010-7a8447de01e1`, branch
`claude/xanadu-sphere-master-599cdb`). The owner's goal (2026-12-03) is to bring the Xanadu sphere up to a fully playable Godot
4.7.2 open world, with party and combat like Esper and the Party Yard and a dev mode / game mode toggle. Your branch is cut from
the master's line, which carries `godot-unity` at cdd953abb: the combat line (`claude/zealous-wiles-500c7d`: morale and
leadership, stamina and consciousness, athletics and stealth, wounds as records, the party's needs, the ability bar, the Test
Wizard) merged on top of Battered Isle. Sub-session 01 builds the streamed ground (`godot/xanadu_open.gd`) and the town table at
the same time; until it lands, work on the coarse sphere (`godot/xanadu_sphere.gd`) and Esper / the Party Yard. Sessions follow
`HANDOFF-SESSION-ARCHITECTURE.md` (sections 2c, 5, 7, 8, 10). The Sim master (rules owner) has no session yet. The owner works
over Remote Control and prefers PowerShell.

## Task

Build milestone **X3, game mode**, from `openworld/xanadu-sphere/handoffs/06-PARTY-COMBAT-MODES.md` (updated on 2026-12-03:
morale, stamina and stealth are now on your branch, not absent). Hand back to the master
(`local_c6d0c1ee-6693-4d83-9010-7a8447de01e1`, SendMessage), never straight to integration.

**Read first, in order:**
1. `openworld/xanadu-sphere/handoffs/00-MASTER.md`: its State and section 3's "Answers".
2. `06-PARTY-COMBAT-MODES.md` and everything it lists:
   - `godot/krator/party/*`, `godot/krator/combat/*`;
   - `esper/es_fight.gd`, `es_dead.gd`, `es_heroes.gd`, `esper.gd` `_make_party`;
   - the Party Yard and its `--demo=` modes;
   - `krator/host_ui.gd`, `es_host.gd`, `toggle_chrome()`.
3. `HANDOFF-SESSION-ARCHITECTURE.md` section 2c (the Sim master's rules).
4. `CLAUDE.md`, `godot/CLAUDE.md`, `.claude/skills/godot-worldbuilding/SKILL.md` and `references/pitfalls.md` (sections 17, 19,
   20), and `.claude/skills/character-modeling/references/pitfalls.md` for bodies and clips.

**A lesson from the combat merge (the coordinator, 2026-12-03):** KCaptives' keeper owns the fallen once a fight is over, and the
fight owns them while it runs. Keep that split when you host fights in the sphere.

**Order of work:**
1. **The toggle as a shared module:** `godot/krator/game_mode.gd`, one autoload or host node that any open-world scene can take
   (EH, Oidong, Esper, the sphere), not a Xanadu-only copy.
   - Swap input, camera and HUD.
   - Hide dev panels and the [T] tuner in game mode.
   - The sim keeps stepping in both modes.
   - `tests/game_mode_test.gd`: toggling twice leaves the world's and the sim's state equal, with a negative.
   - Prove it in Esper or the Party Yard first, then in `xanadu_sphere.gd`.
   - Give 01's coming `xanadu_open.gd` a small, documented hook so it takes the toggle without changes on your side.
2. **The party in the sphere:**
   - a starting party of Xanadu's people (`es_heroes.gd`'s pattern; `peoples.json`), spawned at a town;
   - walking and riding across the ground, with the floating origin once 01 has it;
   - until 01's town table exists, read the towns the sphere already links to, using the table's fields (id, pin, seat height,
     mount radius, scene, sim id) so the swap is one line;
   - `tests/xanadu_party_test.gd`.
3. **Fights in the world**, on Esper's pattern:
   - a sim-rolled encounter is handed to `kparty_combat` near the player, and the result goes back to the sim;
   - the bodies go to `kcorpses` and burial;
   - roll a stand-in encounter (the Tin-Skulls, bandits on the Catch rim) behind a clear interface. Sub-session 05's raids and
     08's predators and Stalkers will feed it later.
4. **Hazards and weather in fights** (`KHazardWorld`, fire), as far as they exist.

**Out of this pass:**
- hire, bounty, trade, talk and petition (step 5): leave named hooks; 04 builds the records;
- save/load and a fast-travel rule: the master will put both to the owner. Don't build them yet.

**Rules:**
- A new mechanic, or a change to the combat/morale/needs numbers, goes ahead on your branch **behind a switch** and is listed in
  your hand-off as a proposed mechanic for the Sim master. Outcomes follow from inputs, never a per-place multiplier.
- Clips, cues or props the party lacks go in the hand-off for the master's content asks (09); don't make them.
- Don't push, merge, publish or spend money (no Meshy).
- Commit on your own branch with `python tools/commit.py -F <msgfile>`. Stage only your files.
- Every mechanic has a headless test with a negative.
- Looks need GPU shots on a lane (`KRATOR_GL=gpu`; `python tools/harness.py lanes`; `harness.py lock --lane rtx -- <godot ...>`),
  inspected. Never call a look done from headless.
- Godot is `C:/Users/travi/Downloads/Godot_v4.7.2-stable_win64_console.exe`. Quote `'--'` in PowerShell. Run tests with a
  timeout.

**Setup in your fresh worktree** (git-ignored data, rule 10.1):
- Hard-link kit packs from `C:\Users\travi\Documents\krator-stage8\godot\data\kits` (with their `.glb.json`).
- Hard-link `godot/data/characters/pieces` as the union of `krator-garments`, `krator-stage8` and
  `.claude/worktrees/bowl-site-plans-ed1578` (the Bus Wizard's pieces; newer file wins). Hard links, never a junction.
- Run `--headless --path godot --import` once.
- `seats_test` and `godot_native_kits_test` fail on the base too (git-ignored data): note them, don't chase them unless your work
  touches them.

**Done when:**
- `game_mode_test.gd` and `xanadu_party_test.gd` are green, with negatives.
- In game mode on the RTX lane, GPU shots (inspected) show the party leaving a town, travelling and fighting a sim-rolled
  encounter, with its outcome back in the sim.

**Hand back:**
- the branch and commits, what's unverified, and the proposed mechanics;
- the content gaps;
- a "Learned" list for the knowledge sweep (into `godot-worldbuilding` and its `.agents/`/`.codex/` copies, and
  `character-modeling` where it applies).
