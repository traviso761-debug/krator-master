# Resume plan after the weekly limit (resets 2026-11-08, 7 pm Central)

The owner's order (2026-11-04): pause new builds; verify and merge what is already built; finish the
biome-rebuild + modularity merge; then reconcile into main / origin.

State on 2026-11-04: `claude/biome-rebuild` in `C:/Users/travi/Documents/krator-rebuild-merge` at b10c2d2be
(origin has 0c4ad8f82). It is 837 commits ahead of origin/main, and origin/main is 48 ahead of it.

## 1. Verify and merge what is built (in this order)

| Branch | Unmerged | What's left |
|---|---|---|
| `claude/awesome-chaplygin-8e2c09` (cloud-merges, `local_160ac8c0`) | 97 commits | the cloud branches it already merged locally; finish its GPU verifies and merge into the rebuild; list which `*-cloud` branches are still out |
| `claude/rebuild-korona-e6da8c` (`local_fe4f6a42`) | merged (f1d14d3fe) | done, all six pages pass --all-views |
| `claude/rebuild-throne-84f84f` (`local_6c5d1d8b`) | merged (dd8b363ab) | shadow switch done; KGROUND step parked on `claude/throne-kground-wip` (49ce51869) |
| cloud kits (cloud-merges) | merged (641818887) | 19 pages GPU-verified |
| `claude/npu-cutout-eaa4ad` | merged (ac8bc6869) | baked-lighting trial |
| `claude/busy-keller-lstwje` (origin; isle-demo sim) | 60 commits (48 already in main) | tried and aborted 2026-11-04: both isle-demo `verify.py` conflict deeply (the rebuild moved them onto the shared `verify_page`; busy-keller added camp, hamlet and sim checks), so they need a careful hand merge plus an isle-demo rebuild. Do it in a session with a full checkout, with the main reconciliation (step 3) |
| core/shadow texture-unit guard (on `claude/awesome-chaplygin-8e2c09`, 2026-11-06) | committed, unmerged | `KSHADOW.units` + refusal to switch on past 16 units. GPU `--all-views`: riftrim (main, barrens, gorge, ice, lakes), swhighlands-treeline and xanadu-gills pass; **riftrim-pass, swhighlands and swhighlands-pillars still fail a program link** (empty info log, a vertex program: another cause, not the shadow switch). Merging it touches every KSHADOW page: rebuild them with the modularity rebuild. The branch also holds the cloud-merges session's uncommitted WIP (hyperjungle savanna, nwlowlands, sedesert, riftrim 89z) |
| `claude/merge-modularity-d24b48` (`local_2d275602`) | bc7c50606, unmerged | PR 20's 101 conflicts resolved against b10c2d2be; pages and baseline are placeholders: re-merge the rebuild branch, rebuild, verify |
| `claude/metropolis-testbed-2b4995` (`local_ce4ceb58`) | merged to 0d14105f9 (69e787122) | uncommitted WIP left in its worktree (interiors, stage) |
| `claude/ancientsvalley-7f521c` (`local_e5fa262d`) | merged (c05df0c79) | plan + station 0, GPU-verified |
| `claude/crystal-cavern-41d1ee` (`local_7ab66818`) | merged (abc18a30e, merge ac3aa3999) | done, GPU-verified; selenite and iron-stained rock are stand-ins until the owner delivers textures |
| cloud: pairs 7, 8, 10, highrift, riftrim, godthrone, nwbay, core-landforms, three ground catch-ups | on origin | through the cloud-merges session; skip any that aren't finished |

Paused (new builds): the Ancient's Valley build, the Godthrone's new stations if unfinished,
High Rift and the rift rim if unfinished, the Throne's KGROUND step.

## Owner's decisions, 2026-11-08

- **One integration pass, verify once at the end.** Freeze new stations. Merge, sources only, in this order:
  1. origin/main and busy-keller (hand-merge its isle-demo `verify.py`);
  2. the core/shadow guard (6be96a8cd);
  3. PR 20's resolved merge (bc7c50606);
  4. the code-complete WIP: riftrim, godthrone (with its new stations), the three ground catch-ups, `claude/throne-kground-wip`.
  
  Then:
  - rebuild everything and run the CPU checks;
  - GPU `--assert` on every page, then `--all-views` on biome, new-station and doors/stairs pages;
  - fix per kit and re-verify only the failures, landing core fixes batched first;
  - write the baseline once; push and merge to main on the owner's word.
- **The ground catch-ups are not finished separately:** they fold into the integration pass, and their faults are fixed in its verify.
- **Keep the hyperjungle savanna's tall grass:** raise its instance cap (555,500 against 250,000) and record why.
- **Fix the floating foliage in sedesert (all four pages) and swbay** while they are rebuilt in the integration pass (7-18% off their limbs per the west catch-up).
- **The metropolis's interiors are committed** on `claude/metropolis-testbed-2b4995` (owner, 2026-11-08): merge them in step 4 with the WIP, and verify them in the integration pass.
- **`claude/fauna-meshy`** (11e43d4be, `krator-fauna-meshy`, 4 commits, `kits/fauna` only) joins step 4's WIP (owner, 2026-11-08): biome pages read `kits/fauna`, so before the rebuild.
- **Gemini's arcology and map work** on `claude/water-migration-merge` (in the main checkout `krator-master`, 2026-11-08) is still in progress. Fold it in before the GPU verify if it lands in time; otherwise merge it after and verify only its pages. Don't touch that checkout.
- **Settlements wait for their own rebuilds** (owner, in the integration session): only longsong and the isle demo are rebuilt and verified in this pass. The other settlement pages the core batch reaches (Girder's hero page among them) stay behind their sources, are listed in HANDOFF's integration paragraph, and keep their baseline entries.
- **Held out: Ancient's Valley beyond station 0.** The owner is taking it to a better state first; station 0 (already merged) stays.

## 2. The modularity merge (PR 20)

`claude/merge-modularity-d24b48` (`local_2d275602`) shows 165 commits not in the rebuild: the PR plus its work in
progress. Resume it after step 1, so it rebuilds once over everything: resolve sources, rebuild from merged
sources (never pick a side on built pages or `PORT-BASELINE.json`), GPU-verify, update the baseline, merge.

## 3. Reconcile into main

Merge origin/main (48 commits) into `claude/biome-rebuild`, rebuild what it reaches, run `tools/test_all.py`
(full, with builds) and `port_baseline.py`, then, on the owner's word, push and merge into main (PR or
fast-forward), then republish the gallery (`README.md` end, `gallery/README.md`).

Spend little: one session at a time, the verify cache and `--lane auto`, `--all-views` only where sources changed.
