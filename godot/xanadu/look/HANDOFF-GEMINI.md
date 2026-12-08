# Hand-off: the Xanadu look pass in Godot (to Gemini, 2026-12-08)

You are picking up a quality pass on the Xanadu biome in Godot. The goal is to take the look of the `xanadu_open`
scene up a level, and fix what is weak about it. This file is all you need to start. Read the repo's `CLAUDE.md` and
`godot/CLAUDE.md` first. Their rules apply to you as well.

## Where you are

- **Worktree:** `C:\Users\travi\Documents\krator-master\.claude\worktrees\charming-rubin-aa913c`
- **Branch:** `claude/charming-rubin-aa913c`. It is based on xs01's branch `claude/xs01-terrain-d60096` at `1e1daed80`.
- **The look pass so far:** two commits, nothing pushed or merged.
  - `ee7f964a7`, pass 1: crown colours, the crown pass, no bare wet-field rectangles.
  - `bec4e04ef`, pass 2: a lighter crown shade, the flowers taken off the crown pass, softened solids.
- **The files of this work:**
  - `godot/xanadu/xa_flora.gd`: the look pass on the flora library. See `_soften_lib`, `_surface_lods`,
    `_soft_normals` and `_dress_lib`, and the constants `CROWN_*`, `PETAL_GLOW` and `SOFT_COS`.
  - `godot/xanadu/xa_sampler.gd`: the sward's sampler (drawn streams, the blended wet field).
  - `godot/shaders/foliage.gdshader`: the uniforms `crown_c` and `crown_b`. Their defaults are off, so other scenes
    draw as before.
  - `godot/shaders/lib/foliage.gdshaderinc`: `fol_crown_shade`.
- **The flora library:** `godot/data/xanadu-flora/` (`world.json`, `world.glb`). It is exported by
  `openworld/xanadu-oidong-highrift/tools/godot_flora.py` from the Xanadu kit (`biomes/xanadu/src/`).

## Rules (the owner's, binding)

- **No push, merge, publish or spending.** Commit on this branch only.
- **Commit with** `python tools/commit.py -F msg.txt`. End the message with your own Co-Authored-By line. Stage files by
  name: never `git add -A`, never a `.uid` file. This worktree has many untracked `.uid` files: leave them.
- **Judge looks only from GPU shots on the RTX lane.** Use the `shoot.ps1` beside this file, and read every PNG before
  you claim anything. Never judge from `--headless` runs.
- **Run one GPU job at a time.** Kill a job only by its PID.
- **Do not run `tools/test_all.py`.** Run the targeted checks instead: `python tools/check_encoding.py`,
  `python tools/check_insulation.py`, and the scene shots.
- **Stay out of xs01's files until xs01 commits them.** In xs01's worktree
  (`.claude/worktrees/xs01-terrain-d60096`) these are uncommitted:
  - `biomes/xanadu/src/55-biome-xanadu-trees.js`
  - the flora export (`godot/data/xanadu-flora/*`)
  - `godot/xanadu/xa_look.gd` (fog_density, aerial)
  - `xanadu_open.gd` (sun_w)
  - `es_ground.gdshader`, including its far-forest block

  The coordinator is the session `local_1d4ea2d9-9d8c-4e73-a1b0-412415f957e4`; ask the owner to relay if you need it.
- **Any change to a kit** (`biomes/xanadu/src/`) must be rebuilt into every build that `python tools/reach.py <file>`
  names, and verified there.
- **Perf gate:** `godot/tests/xanadu_open_perf.gd` must stay at or above 50 fps at the meadow stop. It reads 51.8 fps
  now, so there is little headroom.

## How to see and measure

- **Shots:** `powershell -File godot/xanadu/look/shoot.ps1 -tag <tag>`.
  - It writes to `%TEMP%/xa-look/<tag>/`. Pass `-out <dir>` to choose another folder.
  - The standard views are in `views.json`: meadow-eye, meadow-high, north-rim, trunk-close, meadow-eve and
    crown-under. The owner's three are meadow-eye, meadow-high and north-rim.
  - `-views views-close.json` shoots the close views: lotus-close, lotus-top, crown-close and meadow-eye.
  - A tag that starts with `base` turns the whole look pass off (`KRATOR_XA_PASS=0`), for before shots.
  - `KRATOR_XA_SKIP=vcol,crown,petal,soft` leaves single steps out, for an A/B. `KRATOR_XA_WANT=glow` turns on the
    stronger crown translucency, which is off by default.
  - Each shot run takes about 3 to 4 minutes. Check that the log has the line "xa_flora: the look pass dressed N crown
    parts, M flower parts, K materials read linear".
- **Perf gate (PowerShell):**
  ```powershell
  $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane rtx '--' C:/Users/travi/Downloads/Godot_v4.7.2-stable_win64_console.exe --path godot -s res://tests/xanadu_open_perf.gd '--' --drawn --only=meadow --hours=12 "--out=$env:TEMP/xa-look/perf"
  ```
  - It prints `PASS`/`FAIL meadow ... fps (...) N draws, M prims`.
  - If it fails, look at the primitive count first: it should be about 4.05M.
  - Spike lines dominated by `present_ms` are machine noise. Rerun once before you believe them.
- **The before and after pictures so far** are in the owner's notes folder:
  `C:\Users\travi\AppData\Roaming\Claude\side-session-notes\local_0feedbdf-7bc2-49aa-91a7-fd81dd79d48c\xa-look\`.
  - `base/` is the scene before the work. `c5` to `c8` are the stages since.
  - `c8/base-vs-c8.png` pairs base against now.
  - `c6/crown-close-ab.png` and `c7/crowns-off-vs-c7.png` are the crown A/Bs.
  - `c6/lotus-top-zoom-c5-vs-c6.png` is the trumpet cup, close.

## The open issues, by payoff

1. **The trumpet tree (the lotus trumpet; the owner asked for a quality pass on its flowers).**
   - Godot already keeps its flowers off the crown pass and gives them petal translucency. What is left is geometry
     in `55-biome-xanadu-trees.js` `trumpet()` (lines 177 to 186), which is xs01's file (see the rules).
   - **(a) The cup reads as a spiderweb.** The `x-trumpet` iridBark texture is a ribbed, banded grid. On the funnel's
     lathe UVs (`yy: depth*3`) it draws rings and spokes. Give the funnel's inner and rim rings a leaf-skin colour or
     material, or stretch v.
   - **(b) The side cups look like lampshades.** lv1 cups have 12 radial segments, and the `.82+.18cos` stripe makes
     hard facets. Raise it to 16 to 20 segments.
   - **(c) The flowers are flat stickers in an even ring.** Each is one horizontal `BIO.put('lotus')` card every 0.9 m.
     Make them crossed or cupped blooms, tilted out and up, with uneven spacing and sizes. Drop the 4-point `star`
     sparkle cards on the rim, which read as red crosses.
   - **(d) Flower iridescence never reaches Godot.** `core/world/94-world-export.js:448` writes `aN:false, irid:false`
     for merged leaf parts, because a merged mesh has no `aN` or `aC2` attribute. This is a core change: ask before
     doing it.
2. **Crown structure.**
   - The crowns are kit geometry: sparse clusters of big leaf cards (about 1 m each) on thin twigs. From below they
     show sky gaps, and clumps seem to float where the twig is too thin to read.
   - Fuller crowns (more, smaller cards, thicker twigs at the clumps) are a kit change and cost performance. Measure
     before and after.
   - The Godot-side crown shade is now deliberately light: `CROWN_N` 0.25, `CROWN_SHADE` 0.35, on AO only. Pass 1's
     stronger version read muddy. Tune it only with an A/B (`KRATOR_XA_SKIP=crown`).
3. **Bark richness.**
   - Trunks are vertex colour over one bark texture, with no normal or ORM maps (`godot/shaders/bark.gdshader`; its
     furrow normal comes from luma derivatives).
   - The owner asked for richer bark and leaf materials: normal and ORM maps, subsurface and translucency, AO at crown
     bases.
   - The material library (`core/materials/library/`, `core/materials/PLAN.md`) may have sets to use. If a surface
     has no good texture, ask the owner. Do not invent a procedural stand-in silently.
4. **Parasol pine dishes band.** They show visible rings. Softening rounded the facets, but the banding is in the
   kit's geometry or vertex colours.
5. **The softening cost.** `_soften_lib` takes 4 to 6 s on the library's worker each load (83 meshes, 1.6M vertices).
   Baking the soft normals into the export (`godot_flora.py`) would remove that cost. That is the export xs01 holds:
   coordinate.
6. **Perf headroom is thin** (51.8 fps against a 50 fps gate). Anything that adds cards, LOD-less meshes or a second
   material per part needs a perf run.

## Not for you (pass these on, do not fix them)

- **The double decode elsewhere.** world_import marks vertex-coloured flora materials `srgb_vcol`, so linear colours
  are decoded twice. I fixed this only in xanadu_open, in `_dress_lib`. Other scenes reading the flora library (the
  Vale, Oidong) likely have the same near-black crowns. That is the coordinator's call.
- **The far forest** belongs to xs01: `es_ground`'s far-forest block and `01-FLORA-AIR-PLAN.md` P4.
- **A pre-existing check failure.** `check_core_use` fails on `kits/korona: MISSING core/tags`. It is already on the
  base and not from this work.

## Pitfalls already hit (save yourself the time)

- **Missing bakes flood the log.** The git-ignored bakes `godot/data/xanadu-drawn`, `xanadu-ground` and the like must
  be present, or the scene floods the log with `decode_u16` errors (one run wrote a 193 MB log). They are present in
  this worktree. A fresh worktree needs them copied from xs01's.
- **Godot packed arrays are values.** `(dict[k] as PackedInt32Array).append(i)` appends to a copy. Take a local, append,
  and store it back.
- **Rebuilding a mesh drops its LODs.** `ArrayMesh.add_surface_from_arrays` with the arrays alone loses the import's
  LODs: 6.2M primitives against 4.05M, and the perf gate failed. Pass the old LOD index lists (`_surface_lods`, read
  through `RenderingServer.mesh_get_surface`).
- **The export flattens leaf material flags.** Every leaf record has `irid=false` and `aN=false`, and the same
  `sway_w` (0, 0.05, 0). Tell a flower by `alpha_test == 0.40` in a tree-sized part. The leaves' default is 0.42, and
  the grasses at 0.40 live in the `ug|` ground clusters.
- **The `ug|` ground clusters really carry sRGB bytes.** Keep the decode for them, or the torch lilies wash out to a
  pale peach.
- **PowerShell argument quirks.** In PowerShell a lone `--` must be quoted `'--'`. A one-shot `--shot-batch` JSON
  must be wrapped as `"[" + (ConvertTo-Json $h) + "]"`. The owner prefers PowerShell.
- **The HTML showcase is no use as a reference here.** The Xanadu showcase page is too heavy for the in-app browser,
  and its view selector does not move the camera. Compare against the kit's source instead.
