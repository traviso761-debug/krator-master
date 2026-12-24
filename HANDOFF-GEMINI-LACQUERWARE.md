# Hand-off for Gemini: lacquerware for Xanadu and the Eternians (2026-12-05)

The owner ruled on 2026-11-12 that Xanadu and the Eternians both make lacquerware. Nothing builds it yet. See `TODO.md`, "Lacquerware for Xanadu and the Eternians", and `openworld/TRADE-SCOPE.md` section 7.6. `biomes/twins/PLAN.md:90` already lists Xanadui lacquerware as caravan cargo, so the good has a buyer waiting.

Three parts, in order. Commit each part separately.

## Setup and rules

1. **Wait for the rebuild.** Don't start until the coordinator says the integration session's all-builds rebuild has finished. You share this PC's memory and disk with it.
2. **Make your own worktree from `origin/main`.**
   ```powershell
   git fetch origin
   git worktree add -b gemini/lacquerware ..\krator-gemini-lacquer origin/main
   ```
   - Leave every `.claude/worktrees/*` folder, `krator-stage8` and `krator-master` alone. Others are working in them.
3. **Fetch only the LFS files you need.** For the kits you rebuild that's their `tex/` folders: `git lfs pull --include="kits/xanadu/tex/*,kits/eternian/tex/*,kits/crops/**"`. Without them the pages build black.
4. **Read the docs first.** Read `CLAUDE.md` and `README.md` ("CORE MODULES ARE NOT OPTIONAL"), then each kit's `INDEX.md`, `README.md` and `API.md`.
   - Edit only in `src/` and `targets/`.
   - Never read a fragment over about 30 KB whole. Find its sections with `grep -n '^/\* ===='`.
5. **Machine limits:**
   - one build, browser or Godot job at a time;
   - GPU verifies go through `python tools/harness.py lock --lane arc -- ...`, with `KRATOR_GL=gpu`;
   - stop if C: falls under 20 GB free;
   - kill a stuck process by its PID only.
6. **Git:** commit on your branch. Don't push, and don't merge into main.

## Part 1: the lacquer source (`kits/crops`)

- **Add a lacquer tree** in the crop records:
  - `kits/crops/src/22-crop-material.js` holds the material crops; `abyss-lac` at line 42 is the pattern for a record;
  - or put it in `24-crop-vale-wild.js` if it reads better there.
- **What it is:** a tree tapped for its sap, which cures to a hard, glossy film (like *Toxicodendron vernicifluum*).
- **Where it grows:** it must be native to the Vale (Xanadu) and to the NW lowlands (the Eternians). That can be one tree whose home is both, or one tree each if their climates differ too much. Check each kit's zone on the warmth, pressure and aridity axes (`kits/crops/PLAN.md`, `API.md`) before deciding.
- **Leave `abyss-lac` as it is.** It's the east abyss's insect lac and stays theirs.
- **Name it** with the typed spellings: see `core/names`, and run `node core/names/test-names.js` if you add a native-language name.
- **Done when:**
  - `node kits/crops/tests/test-crops.js` passes, with a new check that `CROPS.forBiome` for the Vale and the NW lowlands returns the lacquer tree;
  - `python kits/crops/build.py` and `python kits/crops/verify.py <dist page> --assert` pass.
- **Log new textures.** If the crop sheet needs a texture that doesn't exist, add it to `core/materials/PROMPTS-NEEDED.md` with a paste-ready prompt. Don't invent a procedural stand-in without saying so.

## Part 2: the lacquer workshop (`kits/xanadu` and `kits/eternian`)

- **Xanadu:** its works and trades are in `kits/xanadu/src/88g-xa-works.js` and `89-xa-trades.js` (and `75-xa-trade.js`). Add a lacquer workshop as a building or works in the same style as the existing ones. Show:
  - tapping buckets or sap pots;
  - drying cabinets: lacquer cures in damp, so a humid curing room or cupboard;
  - shelves of finished bowls, boxes and trays;
  - a polishing bench.
- **Eternians:** find the matching works pattern in `kits/eternian/src` (start at `kits/eternian/INDEX.md`) and add their lacquer workshop. Give it the same function but in Eternian style, which is not a copy of Xanadu's.
- **Real sizes and physical goods:**
  - people are 1.75 m, doors about 2 m, a workbench about 0.9 m high;
  - goods are kilograms with a density;
  - shelves and stores hold a bounded amount: no infinite boxes, and no shrinking goods to fit.
- **Register everything** in `core/tags` before it's drawn, as the kits already do.
- **Done when** each kit rebuilds (`python build.py`) and `python verify.py <dist page> --assert` passes on the arc lane, with one screenshot of each workshop that you have looked at.
- **Fingerprints:** then run `python tools/port_baseline.py`. Update the baseline only for the pages you changed on purpose, and never over LFS pointer files.

## Part 3: the goods and the recipe (the economy sim)

- **The chain:** add lacquer sap → lacquer → lacquerware as goods, with the recipes that turn one into the next.
  - Read `core/simulation/README.md`, `core/simulation/PROPOSAL-XANADU.md` and `PROPOSAL-ETERNIANS.md` first.
  - Xanadu's tuning is in `core/region/data/xan-tune.js`. Find where the Eternians' culture table and tuning live.
- **Who makes and sells it:**
  - the workshop from Part 2 is the producer;
  - the lacquer trees, from Part 1, supply the sap;
  - lacquerware is a luxury export: the caravans carry it, and `biomes/twins/PLAN.md:90` says it travels.
- **Rules:**
  - realistic logistics apply (kilograms, density, bounded stores);
  - the sim's numbers should only move where you meant them to. Run `node core/simulation/test-sim.js`, and every node test under `core/region/` that reads `xan-tune.js`;
  - if a stocks proof or baseline moves on purpose, say which and why.
- **Don't touch:**
  - the Sim master session's open work, its honey routes, cooking oil and Skywatch storage (`claude/sim-master-1203`);
  - lines it changed. If your change has to touch one, stop and say so in your result note.

## When you're done

Write `HANDOFF-GEMINI-LACQUERWARE-RESULT.md` beside this file, giving:
- each part's commit id;
- the tests run and their counts;
- the paths of the screenshots;
- any open canon questions: the tree's name and home, the workshop's look, the price and volume of the trade.
