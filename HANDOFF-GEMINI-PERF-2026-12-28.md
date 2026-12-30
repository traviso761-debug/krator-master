# Hand-off for Gemini: the state of open-world performance, 2026-12-28

For a reviewer with no history in this work. It covers the Xanadu open world (`godot/xanadu_open.tscn`, `--drawn`): frame
rate, video memory, stutter and load time. Code: main at the commit that carries this version of the file. Sections 4 and 5 were
rewritten on the evening of 12-28: the first version's explanations of both were wrong.

`HANDOFF-OPEN-WORLD-PERF-2026-12-14.md` has the detailed breakdown of the ground shader and the city's draws, and a list of
things already tried. Read its "Tried and found to give nothing" and "Constraints" sections before proposing anything there.

**Machine:** RTX 5060 Laptop GPU (8 GB), 15.4 GB of RAM, Godot 4.7.2 Forward+, 1600 x 900.
**Gate:** 50 fps (20 ms a frame).

Every number below says when it was measured. Anything marked **untested** is an idea or a reading of the code.

## Summary

| Problem | Now | Limited by | Who |
|---|---|---|---|
| 1. Qiblai, Laitwal: too many draw calls | 21-36 fps (12-19 to 12-21) | main thread, submitting draws | **Gemini, first choice** |
| 2. First load after any script change | 187-223 s, against about 70 s with the cache | main thread, two steps | **Gemini, second choice** |
| 3. Video memory nearly full | 7.14 GB of 8 GB at Erehwon City | textures and meshes | **Gemini, third choice** |
| 4. Erehwon City with its people | 27-30 fps, against 41 with them hidden (12-28, was 19-20) | main thread, then GPU | Claude |
| 5. The freeze as those people appear | 0.6 s, once (12-28, was 4.1 s) | main thread | Claude |
| 7. System memory | 0.4-0.9 GB of 15.4 free in the city (12-28) | what the game and the other programs hold | open |
| 6. The near ground's shading | 7-10 ms of GPU at Erehwon City (12-14) | GPU | open, hard, much already tried |

**Please leave these files alone while Claude works on 4, 5 and 7:** `godot/krator/sim_crowd.gd`,
`godot/krator/character/kchar_figure.gd`, `godot/krator/glb_mips.gd`, `godot/erewhon/er_sim_layer.gd`,
`godot/xanadu/xa_placed_erehwon_sim.gd`, `godot/xanadu/xa_erehwon_city_mount.gd`. Ideas about them are welcome as text.

## 1. Lake cities: draw calls

From Gemini's own hand-offs (`openworld/xanadu-sphere/handoffs/RESULT-GEMINI-LOWER-LAKE.md` and `RESULT-GEMINI-SOUTH.md`),
not measured again since 12-21:

| Stop | fps | Draws | Render CPU | GPU |
|---|---|---|---|---|
| Qiblai | 20.7-21.5 | 15,700-16,800 | 28-32 ms | 21-24 ms |
| Laitwal | 27.9-35.5 | about 7,700 | 17-22 ms | 27-30 ms |
| Gihon | 41.8-48.5 | about 7,000 | 9-12 ms | 20-23 ms |
| Strongwall, House of the Tempest | 37-48 | 1,400-2,100 | 4-10 ms | 16-22 ms |

- **Qiblai:** hiding `QiblaiCity/Buildings/Buildings` took render CPU from 28 to 3 ms and the frame from 44 to 18 ms. Nearly
  all of the excess is there.
- **Laitwal:** hiding `LaitwalTown` took render CPU from 26 to 4 ms (measured before the larger chunks).
- **Larger chunks have already been used.** 96 m to 512 m halved Qiblai's draws; 96 m to 320 m cut Laitwal's by 41 %, but its
  GPU time went up, because bigger chunks are culled less well. Going further that way is a trade.
- **Erehwon City has the same limit, less severely:** 7,495 draws cost 16-20 ms of render CPU at `city_block` (12-17).

**Untested ideas:**
- Merge each far chunk's static parts into one mesh a material (an HLOD), swapped by visibility range. This attacks the number
  of draws without making the near chunks larger.
- Share materials across a pack's pieces, by atlas or texture array, so more parts fall into one draw.
- Laitwal: cull interior furniture and doors past about 120 m.

Code: `godot/krator/multikit_city.gd` (`build_plan`, `chunk_m`, mesh LODs, the shadow stand-ins).

## 2. Load time

Two windowed runs on 12-28, a few minutes apart, everything else equal:

| `[xanadu_open world]` step | Cache empty | Cache full |
|---|---|---|
| settle ground (building the ground's chunks) | **82.6 s** | 10.7 s |
| carve_rivers | **42.8 s** | 1.4 s |
| twins_relief | 10.1 s | 1.0 s |
| oidong sites | 9.6 s | 4.8 s |
| west sites | 8.3 s | 8.2 s |
| oh sites | 7.9 s | 5.6 s |
| placed sites | 5.6 s | 5.5 s |
| mounts | 4.5 s | 4.7 s |
| twins sites | 4.4 s | 4.0 s |
| dam | 3.7 s | 3.6 s |
| God's Hearth sites | 3.6 s | 3.6 s |
| **the whole world step** | **191.6 s** | **61.1 s** |
| **the whole load** (adds about 9 s of air and weather) | **202.5 s** | **71.4 s** |

Two steps are 113 of the 131 seconds lost. The plants' library also reads for about 32 s on a worker behind this.

**Why it is so often cold:** `godot/krator/kbuild_cache.gd` puts the text of **every** `.gd` and shader file into every key, so
one changed line anywhere rebuilds everything. That is deliberate and safe: the builders reach many scripts through `load()`
at run time, and a stale entry would draw the wrong world. A player meets it after each update; developers meet it all day.

**Untested ideas, in order:**
1. **Narrower keys** for `settle ground` and `carve_rivers`: hash only the scripts those steps can reach. This needs a proof
   that the list is complete, for example a test that records every script loaded during the step and fails if one is missing
   from the key. A stale world is worse than a slow load.
2. **Make the two steps themselves faster.** Both are GDScript loops over heights. `carve_rivers` binning and `height_at` have
   been worked on before (`.claude/skills/godot-worldbuilding/references/pitfalls.md`, sections 53 and 64).
3. **With a full cache,** the largest remaining steps are settle ground, west sites, oh sites and placed sites. The west, oh
   and twins stations already put off their far builds until the eye comes near (`SiteGate.register_deferred` in
   `godot/xanadu/xa_site_gate.gd`), so what is left there is the ground they lay and the first station of each kind. Time those
   parts separately before changing anything.

The cache is off in headless runs. To time it, set `KRATOR_XA_CACHE=1` and point `KRATOR_BUILD_CACHE_DIR` at a scratch folder,
then run cold, warm and warm again.

## 3. Video memory

**What happened:** Erehwon City's people were merged on 12-27 and the city fell to 4-8 fps. The card had run out of memory and
was fetching textures over the bus every frame. Shrinking and compressing the people's textures fixed it:

| Same spot, 12-28 | With people | People hidden | Video memory (Godot's count) |
|---|---|---|---|
| Not compressed | 7.6 fps, GPU 127 ms | 7.8 fps, GPU 125 ms | 7,497 MB |
| Compressed | 22.1 fps, GPU 21 ms | 41.7 fps, GPU 20 ms | 7,136 MB |

- **The limit is close.** Runs at 7.38 GB and under stayed fast; every run at about 7.5 GB collapsed. That leaves roughly
  0.25 to 0.35 GB. Another mounted town, or another program using the card, could bring it back.
- **It does not recover.** Once over, hiding or even freeing the cause left the frame at 125 ms. So "hide it and time again"
  gives the wrong answer here. Compare separate runs.
- **How to see it:** `nvidia-smi dmon -s ut -d 5`. The `rxpci` column read about 300 MB/s in the good run and up to 9,300 in
  the bad one.

**What would help:** nobody has yet listed what fills the 7.1 GB. An inventory (textures by size and format, meshes, render
targets, shadow atlases) taken in the running world is the first step. A share of it may be uncompressed or without a size cap.
`godot/krator/glb_mips.gd` shows how the people's textures are capped and packed at load; `godot/krator/kmat.gd` does the kits'.
A smaller-texture setting for 8 GB cards is a look decision for the owner.

### FSR 2 puts Erehwon City over the card's limit (Claude, later on 2026-12-28)

One run each, 1600 x 900, 16:30, both at a 3D scale of 0.60 (`tests/perf/city_people_probe.gd`):

| Edges | People drawn | People hidden | Video memory (Godot's count) |
|---|---|---|---|
| FSR 2 (the high tier's default) | 5.6 fps, GPU 173.8 ms | 43.8 fps, 17.7 ms | 7,388 MB |
| MSAA (`--aa-mode=msaa`) | 28.9 fps, GPU 21.0 ms | 43.8 fps, 18.6 ms | 7,248 MB |
| FSR 2, `gemini/open-world-perf` merged (ccd71f740c), first launch | 33.5 fps, GPU 21.2 ms | 46.8 fps, 17.2 ms | 6,111 MB |
| the same, second launch | 33.1 fps, GPU 21.1 ms | 46.6 fps, 17.3 ms | 5,988 MB |

About 140 MB decides it. The people's own figures are not the cause: dressing sixty figures as 360 different people one after
another added 13 MB. Gemini's packed textures made the room, and FSR 2 stays the default. With the people drawn a frame is now 30 ms and
the GPU 21 of them, so the main thread is the next thing to look at.

## 4. Erehwon City's people: frame time (Claude)

**Found and fixed on 12-28:** each drawn person asks once a frame how high the floor under them is, with a ray that was handed a list
of 6,493 bodies to ignore. The list, not the ray, cost 0.22-0.24 ms a person, about 14 ms a frame for sixty. The ray now has no
list: it asks again past a body only when it meets one that is not a floor. 0.005 ms, and the same height to 0.00000 m at
4,000 places.

The rest, one run in the real city after the fix (sixty people drawn, 1600 x 900, MSAA, before FSR 2 was merged):

| | fps | Frame | GPU | Render CPU | All scripts | Draws |
|---|---|---|---|---|---|---|
| Everything on | 27.1, 29.6 | 36.9, 33.8 ms | 23.0, 24.4 ms | 11.7, 10.6 ms | 9.7, 9.0 ms | 7,687 |
| Simulation not ticked | 32.6 | 30.6 ms | 25.7 ms | 11.0 ms | 3.5 ms | 7,687 |
| People hidden, simulation stopped | 40.9 | 24.4 ms | 20.1 ms | 9.1 ms | 3.4 ms | 5,409 |

- About 5.5 ms is the simulation's tick, about 1.7 ms of it moving the figures. Drawing the people is the rest: 2,278 draws, 38 each.
- **Untested:** the city's crowd sets only `far_mesh_dist`. Girder, Mav's Refuge and Skyroost also set `far_share_dist`,
  `near_ik_max`, `mid_mesh_dist` and a shorter `cull_dist`.
- Without the people the city is still under the 50 fps gate. That part is section 1's.

## 5. Erehwon City's people: the freeze (Claude)

**Found and fixed on 12-28.** Three things ran on the main thread as the first people appeared: each of the two bodies built a
4.4-million-entry table of which clothes hide which skin (1.4-1.6 s each), the wardrobe was searched from end to end for every piece, and
the clothes were read from disk. The table is now packed and made with the mesh, the wardrobe has an index, and the clothes are read on
a worker that no longer holds up the towns near by.

| | Before | After |
|---|---|---|
| The longest frame as they appear | 4.1 s | 0.6 s |
| First people, after the city stands | 65 s | 27 s |
| Dressing sixty people (headless) | 10.9 s | 2.7 s |

**What is left:** in the test the camera jumps to the city, and for the next 16 s or so there are frames of 0.3-1.3 s. No person exists
yet then: it is land, trees and buildings streaming in. A player walking there meets less of it. Nobody has split it up yet.

## 6. The ground

At `city_block` the nearest two rings of ground cost about 10 ms of GPU, nearly all of it shading (12-14). A control map, a
cheaper noise hash, and compiling blocks out by region were tried and gained little or nothing. MSAA off saves 11-13 ms of GPU
there, but only 2-5 fps, because the main thread is then the limit (12-17). That is why the draw calls come first.

## 7. System memory

The computer ran with 8 to 950 MB free during these runs. In one, with memory exhausted, single frames took up to 16.7 s; it did not happen
again. Free memory is worth writing beside every timing here.

- The game holds about 3.4 GB before the city's people and 4.3 GB after: the two bodies and their clothes take **about 900 MB**. Claude
  means to look at this next.
- Nobody has listed what the other 3.4 GB is.

## How to measure

Run from a checkout's root, in PowerShell. **Every Godot run goes through the shared GPU queue** (at most two at once on this
machine), and only one open-world run fits in memory at a time. `<godot>` is the Godot 4.7.2 console program.

```powershell
# one stop at one hour, with each group hidden in turn; add --only=laitwal, gihon, city_block, strongwall
python tools\harness.py lock --lane rtx --stall 400 --desc "gemini: qiblai draws" -- <godot> --resolution 1600x900 --path godot --script res://tests/xanadu_open_perf.gd -- --drawn --groups --only=qiblai --hours=12 --ablate --out=<dir>
```

```powershell
# Erehwon City with its people and without: fps, GPU, render CPU, draws, video memory
python tools\harness.py lock --lane rtx --stall 400 --desc "gemini: city people" -- <godot> --resolution 1600x900 --path godot --script res://tests/perf/city_people_probe.gd -- --drawn --hour=16.5
```

- Switches: `--no-erehwon-sim` (no people), `KRATOR_CROWD_PACK=0` (their textures uncompressed), `--no-grass`, `--no-flora`.
- The load prints its own steps: look for `[xanadu_open world]` and `[xanadu_open load]`.
- `Performance.TIME_PROCESS` is **not** script time here. Rendering runs on the main thread, so it includes waiting for the GPU.
- The laptop GPU drifts by 3-4 ms as it warms. Compare inside one run, or repeat.
- The kit packs are not in git. If more than half a city draws as plain boxes, they are missing and the numbers mean nothing.
- **Xanadu's high tier now draws through FSR 2 at 77 %**, and `dyn_res` may take it down to 60 %. Every table above is from before that.
  To compare with sections 3 and 4 add `--aa-mode=msaa` (`dyn_res` was on in those runs too). The stops of `xanadu_open_perf.gd` hold
  the scale still by themselves.

## Rules for any change

- **The look is the owner's.** Anything visible needs before and after pictures and the owner's yes. Occlusion culling
  was measured at street level in Girder, Esper and Erewhon: 1 to 7 % fewer draws and at most 3 % of the frame. The owner left
  it off on 12-23, so do not start there.
- **The ground's noise is mirrored on the processor** (bushes, gullies, baked cells). Changing it moves the woods.
- Work on your own branch from main. Do not push to main and never force-push. One subject a commit, with numbers before and
  after from the same machine and session.
- Tests to run for a change to cities or loading: `xanadu_open_test`, the town's own mount test, and the perf stop you changed.

## What to send back

A `RESULT-GEMINI-PERF.md` with, for each item: what you measured (command, hour, fps, render CPU, GPU, draws), what you changed,
the same numbers after, pictures if anything visible moved, and what you tried that did not help.
