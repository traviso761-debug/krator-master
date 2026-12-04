# Handoff for Gemini: getting scale model 5.1 into the project

Written 2026-11-01 against `gemini-loom-chasms` at cc6dd36e0. The branch is on origin; it is 29+ commits ahead of the merge base with
`claude/biome-rebuild`. Read this first, then `CLAUDE.md`, `tools/scale-model/BRIEF-GEMINI.md` and `biomes/STATIONS-MAP-5.1.md` (the
owner's station review; it is on `claude/biome-rebuild`, with a copy in this worktree).

**The work is good.** The landforms follow the biome plans closely, and it put Godthrone back on its plan. What is left is
integration: the checks, the docs, a few map bugs, and agreeing one coordinate frame. Claude merges the map into
`claude/biome-rebuild` once this list is done, so **do not merge it yourself**.

## Scope from the owner

- **Settlements are intentional.** Do not revert their moves, renames or removals.
- **Map work on the new regions is fine, and you may carry on with it.** Biome kits and the open world will not reach the new north and west
  for some time (Copper Glacier is the exception), so do this list first, and don't plan kits or open-world cuts there.
- **Kits come later, not on this branch.** Copper Glacier, Siphon Pits, Loom-Chasms, Mid Basin, High Rift, the NE outer wall and Outland Gate will need
  them. The kits belong to the rebuild's queue.
- **Freeze the old area after this list.** Biome stations are about to be re-surveyed on the map, so once this list is done the old
  map holds still, and any later edit there needs the owner's word. The new regions can keep moving, provided a change stays out of the old area.
- **The NE outer wall polygon** you are finishing goes in as planned.

## 1. The failing test (must fix)

`python3 tools/scale-model/tests/test_smodel.py` stops at:

```
AssertionError: smodel.terrain.weather is edit_423.weather
```

`weather` was changed on purpose (valley broadening, direction jitter). The test keeps a list of functions that changed on purpose
(`grid_fields`, `carve_river`, `region_mask`). Add `weather` to that list, with a check that runs it.

**This is the only failure.** Claude ran the test with the assertion turned into a report on 2026-11-01: every other check passed.

The test does not cover `tier1_biomes`, `tranche2_biomes`, `tranche3_biomes`, `volcanoes`, `east_abyss`, `se_provinces`,
`nw_expansion` or `biome_transitions`, and it is not in `tools/test_all.py`. Section 2's checks are the start of that cover.

## 2. Map bugs (must fix)

1. **Lesser Throne is flattened.** `vents.json` says rim 6,880 m and crater floor 6,070 m at old px 858,524 (new 1130,854), but the
   ground is 4,183 m, and only 5,028 m at most within 12 km. The cause looks like tranche 3's "flat geothermal geyser basin at
   (858, 524)" running over `volcanoes.py`'s stratocone: same point, later pass. Restore the volcano; put the basin elsewhere, or
   drop it. Check that `tube_lesser_06` and the buried monastery still sit in it.
2. **Add a check for this class of bug:** every vent with a `peak` has ground within 400 m of it inside 12 km. Today that fails at
   Lesser Throne. It also flags the Godstep vent (peak 2,850 m, 5,653 m within 12 km) and the vent at old px 735,1142
   (peak 9,493 m, 10,349 m within 12 km): these two may be fine on a slope, so look at each and exempt it with a reason, or fix it.
3. **Settlement guards:** when a later pass overwrites an earlier one, the earlier pass's guard no longer protects it. Run the
   lake-level, river-descent and settlement-pad checks after the *last* pass, not per module.

4. **Farport and the tsunami** (the owner: the tsunami reaches Farside; `biomes/STATIONS-MAP-5.1.md` has the reasoning):
   - Move Farport's pin to the near-shore plateau at about px 294,588 (5.1 canvas), about 212 m. This is an owner's decision, not a revert.
   - Līng-Mā (`r002`) ends 29 m above the sea, and the cell at px 283,587 holds water at 104 m beside a sea at 0 m. Grade the last reach
     down to the sea, as an estuary under the plateau, so the harbour has real water. Keep the plateau above the wave.
   - Say what the wave's crest and run-up are, as one number in `model/data` or the README: the review assumed about 100 m. Keep the
     scour bench and chevrons on Farside's coast.

## 3. One coordinate frame (must fix)

The repo now mixes two canvases:

| Where | Frame |
|---|---|
| Model data, `regions`, `settlements`, Spider Lake's plan, `build_425_report.json` | new (1821x1723) |
| `biomes/loom-chasms/PLAN.md`, `region98_99.json`, its `station.json` files, `biomes/siphon-pits/` | old (1549x1393) |
| Every existing biome plan, and page code (`site:{px,py}`) | old |

- **Convert the Loom-Chasms and Siphon Pits docs and records to the new canvas**, and say so at the top of each.
- **Add one helper,** `smodel.page.legacy_px(px, py)`, and take the shift (272, 330) from one constant in `model.json`, not from
  `EXPAND_DX` here and `DX_F` there.
- **`extract_region.py`'s automatic shift must be explicit.** It guesses from the canvas size; give it a `--legacy-px` flag or an
  error when the input's frame is unclear, so a wrong guess can't produce a good-looking cut of the wrong place.
- **Leave the existing biome plans and page code alone.** Claude converts them during the rebuild.
- `biomes/nwouterwall/build.py`, `region/far.py`, `rift/stations/bake_far.py`, `openworld/*/build.py`, `settlements/longsong`,
  `settlements/pinnacle-rock` and `kits/resources/build.py` read cuts or model data. Check that each still reads the format: do not re-cut them
  yet.

## 4. Docs and repo hygiene (must fix)

1. **`tools/scale-model/README.md`:** it still says version 4.23 at the top and has no sections for 4.24b, 5.0 or 5.1. Add them in the
   existing style: what the owner asked, what the script did, the numbers.
2. **`tools/scale-model/model/INDEX.md`:** the grids still say 774 × 696 and 1549 × 1393. New keys (`tubes`, `volc`) need rows.
3. **`BRIEF-GEMINI.md`:** update the grids and workflow, or mark it as historical.
4. **Remove the three committed pages.** `scale-model-4.24.html`, `-5.0.html` and `-5.1.html` are 20 MB each, outside LFS, and
   changed in every commit. The brief says not to commit built pages: `git rm` them, ignore them, and build to `model/dist/`.
5. **Scripts:** a script is the record of an edit. Move finished edits to `history/` with their reports, and make `edit_424.py`,
   `build_425_master.py` and `smodel/*` reproducible from a stated starting point. Say which of them is the real route to today's
   data, and whether running it twice gives the same data (fixed seeds, the repo rule).
6. **River names:** 852 of 871 changed. Make sure `river-names-5.1.md` gives id, old name and new name for every river, so plans can be
   updated from it.
7. **`biomes/spiderlake/PLAN.md`:** it targets `biomes/engine/`, which doesn't exist. Kits are on `core/`. Spider Lake is parked, so
   add one line at the top saying so.
8. **The Loom-Chasms page:** `biomes/loom-chasms/dist/loom-chasms.html` has no `src/` or `build.py`. Remove it, or keep the source
   beside it and mark it a showcase, so `check_core_use.py` and the gallery tools don't take it for a kit.
9. **Don't commit the two untracked sound briefs by accident.** `biomes/NEW-BIOMES-SOUND-DESIGN-BRIEF.md` and
   `biomes/STATIONS-AMBIENT-AUDIO.md` are yours to commit deliberately or leave.

## 5. Project checks (must pass)

Claude ran `python3 tools/test_all.py --no-build` on this branch on 2026-11-01: **94 of 95 steps pass.** The failure is
`tools/dep_graph.py`, listed below. Rebuilds were not run. Run the same command after your changes, and `tools/check_core_use.py` if
you add anything under `biomes/`.

The three edges it reports (`core/atmos -> kits/ancients`, `core/atmos -> kits/ringsea`, `kits/ancients -> settlements/span`) come from
`claude/biome-rebuild`, not your work. **Leave them:** they're on the core pass's list.

Read `CLAUDE.md`, "Write code that is the same on every machine": every text-mode `open()` names `encoding='utf-8'`, every written
file also `newline='\n'`, and paths written into data use `/`.

## 6. Hooks into the rebuild

**Do not rework the branch history,** and don't merge `main`, `claude/biome-rebuild` or `claude/water-migration-merge`. For the merge
Claude handles:

- `HANDOFF-REBUILD.md` is the one conflict with `claude/biome-rebuild`: leave it alone from now on.
- `claude/water-migration-merge` has an older scale-model build (2d18657b6). The merge takes your version of `tools/scale-model/`.
- Tell Claude when you're done, with the commit id and each check's result. Do not say a check passed unless you ran it.

## Done means

- `test_smodel.py` runs to the end and passes, with the vent check added.
- `tools/test_all.py --no-build` fails only on the three dependency edges above.
- Sections 2-4 are done, and Lesser Throne is visibly back in a crop you looked at.
- `python3 tools/scale-model/model/build.py` builds from a clean checkout, and the README's 5.1 section gives the numbers.
- The handback lists what the work leaves stale.

## Round 2 (Claude's check of 203d69d58, 2026-11-02)

**Passed:** `test_smodel.py` (80 checks), `test_all --no-build` (only the three known dependency edges), `model/build.py`, Lesser Throne, Farport, the estuary, the wave figure, the removed pages, `legacy_px` and `--legacy-px`. Good work.

**Still to do:**

1. **Commit is local: push `gemini-loom-chasms`.** Origin is at cc6dd36e0.
2. **Re-survey the Loom-Chasms and Siphon Pits stations.** Their px were shifted correctly, but their values date from 4.24 and the SE remodel moved the ground. Stated -> map: caelum 4,650 -> 3,013 m, loom 750 -> 344 m, cradle 2,180 -> 2,738 m, monocline 1,350 -> 2,081 m, arete 4,220 -> 2,250 m (-17.5 -> +18 °C), pitfloor 3,800 -> 2,277 m, scarp 3,350 -> 2,747 m, terraces 2,150 -> 2,750 m. Move each site to ground that fits its station, or rewrite the record from the map, and update both `PLAN.md` files. Add a check: a station's stated base within 150 m of the ground at its px.
3. **`r_hr_verdigris` crosses a ridge:** 2,573 m to 6,407 m and back at about px 1336,1657. Reroute it.
4. **Rivers:** 59 of 885 climb over 50 m along their course (worst after that: r432, r203, r033, r422, r260; 300-440 m). Separate real faults from sampling, fix the real ones, and add a check.
5. **Outland Gate gets a kit** (the owner, 2026-11-02), so `biomes/outlandgate/PLAN.md` stays active. Nothing to change.
6. **`model/INDEX.md`:** the tubes row says 10 systems with `path_px`; the data has 15 with `px`. `nw_expansion.py` still has its own `DX_F = 272`: take `smodel.page.LEGACY_SHIFT`.
7. **Old-area moves:** the last commit changed about 4.6% of the old footprint by over 25 m, some of it after the freeze was asked for: up to 1,247 m in Farside's north (px ~353,451), up to 1,644 m on its coast (px ~278,608), and up to 1,797 m in the NW outer wall (px ~495,350). Say in the README why each moved. The NE outer wall's moves are expected. **The old area freezes now.**

## Round 3 (Claude's check of 3e35e605f, 2026-11-02)

**Merged into `claude/biome-rebuild` as 538c814d1.** `test_smodel.py` passes 93 checks, the model builds, stations match the ground, no river climbs over 50 m, and Lesser Throne and Farport hold. Excellent. **The old area stays frozen**, except for the items below. Work on a branch cut from `claude/biome-rebuild`, not `gemini-loom-chasms`, and say which commit you started from.

1. **River names must be stable.** Round 2 changed 453 of 885 names, including `r002` (Līng-Mā to Hōng-Mā), though your README still says Līng-Mā. A name depends on something that moved, so it's probably order-dependent. Key each name on `(river id, tongue)` through a stable hash, freeze today's names once the owner has seen them, add a test that names survive an unrelated edit, and fix the README.
2. **Re-cut the seven blast basins in `ancient's valley`, last in the pipeline.** Later passes erased them: 406,908 stands above its rim, 398,966 is about level with its own, and 450,896 reads only 50 m deep. Two are drowned at -431 m and -521 m, though `biomes/ancientsvalley/PLAN.md` describes a 17 m lake. Settle the lake level and make each basin read, with its vitrified rim. `biomes/ancientsvalley/PLAN-ANOMALIES.md` sections 1 and 3 say what they're for: four need dry ground.
3. **The southern Inner Wall scarp.** The owner asked for it in the next model update (`biomes/clifflung/PLAN.md` section 14, item 1, on branch `claude/cliff-lung-proposal-75033f`). Sculpt it to that profile.
4. **Explain the rest of the old-area moves in the README:** up to 1,874 m in Stalker Gate (px ~1383,1163), 1,338 m in Region 99 (~1676,1153), and 1,247 m in the Rift's `w rift highland` (~378,1277). Most are probably river work; say so, and restore any that weren't meant.


## Round 4 notes (collected 2026-11-03)

1. **README error:** the 5.1 README's "Throne px 1060,854" disagrees with the data; the Throne's vent is at 847,834. Correct it.

