# Brief for sub-session 01 (terrain, streaming, town table)

Written 2026-12-03 by the master. Start it from branch `claude/xanadu-sphere-master-599cdb` (a8c4131e3 or later) in its own worktree,
branch slug `xs01-terrain`, title "Xanadu sphere 01: terrain, streaming, town table", context fresh.

## Background

You are sub-session 01 of the Xanadu sphere master (Claude session `local_c6d0c1ee-6693-4d83-9010-7a8447de01e1`, branch
`claude/xanadu-sphere-master-599cdb`). The owner's goal (2026-12-03) is to bring the Xanadu sphere up to a fully playable Godot
4.7.2 open world. The terrain bar is the Oidong / High Rift valley (`godot/oidong.gd`) and the Eastern Highlands open world
(`godot/ehighlands_open.gd`). Today the sphere is a coarse 2 km/px ArrayMesh: `godot/xanadu_sphere.gd`, from
`openworld/xanadu-sphere/tools/export_godot.py`. Your branch is cut from the master's line, which carries `godot-unity` at
cdd953abb (the combat merge, on top of Battered Isle) plus the master's handouts, State and the owner's answers. Sessions follow
`HANDOFF-SESSION-ARCHITECTURE.md` at the repo root, especially sections 7, 8 and 10: state lives in files; git-ignored output is
named in the hand-off; knowledge sweep at hand-off. The owner works over Remote Control and prefers PowerShell.

## Task

Build milestone **X1, the ground**, as `openworld/xanadu-sphere/handoffs/01-TERRAIN-WORLD.md` sets out. Hand everything back to
the master (`local_c6d0c1ee-6693-4d83-9010-7a8447de01e1`, SendMessage), never straight to integration.

**Read first, in order:**
1. `openworld/xanadu-sphere/handoffs/00-MASTER.md`: its State, section 2a, and section 3's "Answers" table (the owner's decisions of
   2026-12-03).
2. `01-TERRAIN-WORLD.md` and every file it lists.
3. `CLAUDE.md`, `godot/CLAUDE.md`, `.claude/skills/godot-worldbuilding/SKILL.md` and `references/pitfalls.md` (sections 9, 10, 14,
   17, 19, 20).
4. `GODOT-PLAN.md` M7-M9, and `godot/PERF-road.md`.
5. `openworld/xanadu-sphere/ref/erehwon-benchmark-plan.md` and `erehwon-grand-capital-plan.md` sections 1-2 (Erehwon's ground,
   which you own).

**Decisions already made (do not reopen):**
- **D1, extent:** settlement-grade ground for Xanadu, the lake, the provinces, the Opal valley, Godshearth and the Twins. Oidong's
  native valley is joined as it is, not rebuilt. The Catch and High Rift stay coarse.
- **D10, pipeline:** native rings (the Eastern Highlands lineage: `eh_region_ground.gd`, `bake_region_ground.py`,
  `bake_region_trails.py`), with `world_stream.gd`'s floating origin added (rebase every 4 km). Erehwon's existing station bake
  (`godot/data/erehwon-vale/`, Oidong's ring format, from `settlements/xanadu/tools/bake_erehwon_station.py`) is blended in as that
  town's own ground. It is not a third lineage.
- **The master's calls:**
  - bake tools go in `openworld/xanadu-sphere/tools/bake_*`;
  - the playable scene is a new `godot/xanadu_open.gd` / `.tscn`; keep `xanadu_sphere.gd` as the coarse far land and dev map;
  - any streamer variant goes in `godot/krator/xa_region_ground.gd`.
- **D8, pins:** the scale model's current pins win.
- **D11a′, Mount Abora:** Grēṭ-Āil's long isle is now Mount Abora, an island cone 2,480 m high (3,000 m over the lake at -520 m),
  19.1 km north of Erehwon.
  - This is scale-model edit 46. With edits 47-48 (Grēṭ-Āil's pin 845.075,1502.493; the three march forts inside the Sultanate,
    with roads from Erehwon), it is on Integration 2's `claude/merge-godot-unity` (merge 222e05d0d), **not on your branch**.
  - Read the model from there read-only (`git show`, or a skip-smudge checkout) until it lands on main.
  - The north-shore Abora in `bake_erehwon_station.py`'s `CONES` is dropped: make the bake follow the model.
  - Integration still owes the re-cuts of xanadu-lake-shore, xanadu-north-shore, xanadu-oidong-highrift and the Azure Dream's
    region. Don't call Erehwon's ground final before they land. `openworld/xanadu-north-shore/verify.py:47` still reads the old
    isle point 845,1504; fix it with the re-cut.

**Order of work:**
1. **The town table first** (step 6). Send it to the master as soon as it exists, because 02 (the towns) waits on it. One record
   per place:
   - id and pin (from the scale model);
   - seat height and mount radius;
   - which scene or kit builds it;
   - its sim id.

   Erehwon, the 20 lake towns, Qiblai, Theodiga, Gihon, Strongbow, Kirstabal, Lāiṭwāl, Thalaba, Phēr, Strongwall, Grēṭ-Āil and
   the Marches' forts.
2. The floating origin (step 5).
3. The bake (step 2). Check the caldera and the Rift drop with a negative.
4. Water (step 3), then trails (step 4), then streaming and perf (step 7), then flora (step 8).

**Rules:**
- A change the scale model needs goes to the master as a proposal (coordinates, reason). Never edit `tools/scale-model` yourself.
- Don't push, merge, publish or spend money.
- Commit on your own branch with `python tools/commit.py -F <msgfile>`. Stage only your files.
- Every check has a negative.
- Never call a look done from a headless run: GPU shots on a lane (`KRATOR_GL=gpu`; `python tools/harness.py lanes`; Godot GPU
  runs through `harness.py lock --lane rtx -- <godot ...>`), inspected.
- Godot is `C:/Users/travi/Downloads/Godot_v4.7.2-stable_win64_console.exe`. Quote `'--'` in PowerShell.

**Setup in your fresh worktree** (git-ignored data, rule 10.1):
- Hard-link the kit packs a scene needs from `C:\Users\travi\Documents\krator-stage8\godot\data\kits` (with their `.glb.json`).
- Hard-link `godot/data/characters/pieces` as the union of `krator-garments`, `krator-stage8` and
  `.claude/worktrees/bowl-site-plans-ed1578` (the Bus Wizard's; newer file wins). Use hard links, never a junction to one source.
- `git lfs pull` only what you need.
- Run `--headless --path godot --import` once.
- Name where `godot/data/xanadu-ground/` lives in your hand-off.

**Done when:**
- `tests/xanadu_open_test.gd` is green, each check with a negative:
  - no step at ring seams;
  - water falls all the way down every river;
  - collision under every town in the table;
  - the floating origin holds at 400 km;
  - at most N chunks held.
- The RTX-lane perf probe holds ≥ 50 fps at the `xanadu` route's four stops (STACK-PLAN §8).
- Shots at three hours of day, inspected.

**Hand back:**
- the branch and commits, what's unverified, the bake's location, and the perf numbers;
- a "Learned" list for the knowledge sweep (tips, pitfalls, bugs and where else they could live) into `godot-worldbuilding`, with
  its `.agents/` and `.codex/` copies.

Report the town table as its own early milestone.
