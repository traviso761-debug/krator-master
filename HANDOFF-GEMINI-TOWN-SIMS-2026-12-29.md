# Hand-off for Gemini: the rest of the town sims onto the shared recipes (2026-12-29)

The owner wants every Godot town to run on one shared sim, its works on one shared list of recipes, checked by one
audit. Six are done (Esper, Battered Port, Longsong, Erewhon, Loj Twenny, Kautoa with Valapo); two more (Girder and Pinnacle Rock) are the worked example this hand-off was written on. This is
what is left, in order, with the way it is done and the traps already met.

**Read first, in this order:** `CLAUDE.md`, `godot/CLAUDE.md`, `.agents/skills/sim-integration/SKILL.md`, then
`godot/krator/sim/RECONCILE.md`: section 7 (the owner's decisions; they are settled) and the two last "on the registry"
entries of section 5 (Kautoa; Girder and Pinnacle Rock), which show what a finished town looks like.

## Where to work

- Branch from `claude/town-audit-adapters-c95cc8`. It is **local, not pushed**, so work on this machine, in a worktree of
  its own on a branch named `gemini/town-sims`:

  ```powershell
  git worktree add -b gemini/town-sims ..\krator-gemini-town-sims claude/town-audit-adapters-c95cc8
  ```

- Do not work in the Claude worktree itself. Do not push, and do not merge: the integration session merges. Leave a
  `RESULT-GEMINI-TOWN-SIMS.md` at the root with what was done, each town's audit line, and what is open.
- A fresh worktree lacks the git-ignored inputs (kit packs under `godot/data/kits`, character pieces) and may hold LFS
  pointers. Import once before any test. A missing pack shows as missing geometry, not as a sim fault.
- One commit a town. `python tools/commit.py -F msg.txt`, files staged by path. Never stage `.uid` or `.import` files.

## Left to do, in order

1. **Mav's Refuge** (`godot/mavs_refuge/mr_sim_layer.gd`). Same culture and same family as Girder: take
   `godot/girder/gi_works.gd` and the works, yards, beds and pack-train code of `gi_sim_layer.gd` as the pattern. It has
   its **own** adapter (`godot/tests/sim/adapters/mavs_refuge.gd`), not Girder's. Its four-day audit now: 22 passed, 3
   failed: C9 (76 missed meals), C11 (people standing in one another), G1 (prism resin piles up, 598 to 2470 kg).
   Its trains and herds also still move the old way: move them to `KBeast` (below).
2. **Skywatch** (`godot/skywatch/sw_sim_layer.gd`, 11.8k lines). The reference sim. It has an adapter. It is big: do its works alone, touch
   nothing else in it.
3. **Esper** (`godot/esper/es_sim_layer.gd`). Its recipes are on the registry through code of its own; it should go
   through the shared `KTownLines`, as the towns after it do. Its audit must read the same before and after.
4. **The other towns with a sim file and no adapter:** Ys, Gihon, Qiblai, Strongbow, Lightwall, Deep Ward, Warden,
   Lizardmen. First write down for each what it is (a real sim, a crowd with a small ledger, or a replay of an exported
   record), in RECONCILE.md. **Stop there and ask the owner** which should become full sims: the ruling so far is that
   the thin layers wait until they get a real economy.
5. **A fifth registry check:** no town file may state its own production rate or time for something the registry has a
   recipe for (`godot/tests/sim/ktown_registry_test.gd`; give it a case that must fail).

Not part of this: new walk animations, new props or textures, farms and hamlets round Erehwon City, the open world.

## How one town is done

1. Run its audit for 10 days **before** changing anything, and keep the log.
2. List its works: what each makes, from what, with how many people. Write them as plain data (`<town>/<xx>_works.gd`).
   Match each to a recipe in `godot/krator/sim/registry.json`.
3. A product with no recipe: look for the nearest one first. A new recipe is an **estimate**: mark it so in the registry
   and list it in RECONCILE.md for the owner to accept. Never copy a town's old number in as fact.
4. Run the lines through `KTownLines`, over `KTownStore` holds, `KTownCarry` orders and `KTownBooks`.
5. Add the town to `ktown_registry_test.gd`. Run its 10-day audit again, its own test, and the registry test.
6. Take GPU pictures of its yards and stores, and look at them.
7. Write its section in RECONCILE.md.

**Rules that are easy to break:**
- The same act takes the same time in every town (`KGamePace`), and the same recipe the same time and materials. Only skill, tools,
  power, tech and body mods change a rate.
- A good is kilograms in a bounded, drawn container, moved by a carrier. No bottomless store. Nothing appears or vanishes.
- Regional products are made only in their region; electronics and the like only by the polities ranked for them.
- A failing check is a fault to find, not a threshold to move. Do not edit the audit or its limits to pass a town. If a
  check looks wrong, leave it failing and say why in the result file.
- Read a number from a run before writing it down.

## Checking

Godot is `C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe`. Every run takes a lane, at most two at once,
and never starts outside one:

```powershell
python tools/harness.py lock --lane auto --stall 60 -- C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --headless --path godot --script res://tests/sim/town_audit.gd '--' '--town=mavs_refuge' '--days=10'
```

- Quote the `'--'` in PowerShell. Never wrap a lane job in a timeout, and never stop another session's run.
- A 10-day audit takes 20 to 45 minutes. **Four days is not enough**: several faults only showed on day 4, 6 or 11.
- Targeted checks only, not the whole `test_all.py`: the town's test, the registry test, the audit, `tools/check_encoding.py`.
- A log saying `"mem" is null` ran short of memory: do not believe that run. Do not run a picture run beside a heavy test.

## Traps already met

- **Buyers who arrive to an empty shelf.** Two people set out for the same last loaf and one walks home hungry, for
  hours. Girder keeps a shopper's share for it while it walks (`_kept_for`, `_kept`, `_errand_kg`).
- **Porters stop eating around day 6** if food they buy goes to a store instead of their pantry (`_task_unload`).
- **The nearest thing, not the scarcest,** when nothing is within the usual round, or a baker walks five hours for fruit.
- **A trace with bigger time steps is another run.** The audit steps one minute; a trace that steps ten did not show the
  fault. Trace inside the audit's own loop.
- **Yards** must stand within about 9 m of the train's stop, off the road and off the crops.
- **Fodder** is most of a herding town's weight. A big jump in kilograms made is not a fault by itself.
- GDScript hashes of `"x:1"` and `"x:2"` are one apart: mix them before using them as random draws.

## Animals: KBeast (the owner, 2026-12-28)

"Animals ... aren't supposed to be like trains on tracks." `godot/krator/kbeast.gd` moves them: `on_road` for a pack
train, `graze` for a herd, `go` to a spot, `legs` to play the walk at the rate of the ground covered. The sim keeps the
train's place, goods and stops; KBeast decides only where the body is drawn, and no sim reads it back. The pattern is
`_step_convoys_visual` in `gi_sim_layer.gd` and the herd loop in `gi_hamlets_ranches.gd`; the test is
`godot/tests/kbeast_test.gd`. Move each town's animals over as you do the town.
