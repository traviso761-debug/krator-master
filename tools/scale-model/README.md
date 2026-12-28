# Scale model tools

The **Krator Scale Model** artifact (https://claude.ai/artifact/N76KxfMXL5C7hfRGHKJK5q), version 5.1, and the tools
that edit it. Since 2026-10-28 the page is a build like every other Krator build: its source is in this repo, and the
page is written from it.

## Layout

| Path | What |
|---|---|
| `model/src/` | the page's markup, style and script, in 25 fragments (`model/INDEX.md`) |
| `model/data/` | the `DATA` object: each raster a PNG or JPEG (in LFS), each list or object a JSON file (one record a line), the key order and scalars in `model.json` |
| `model/build.py` | writes `model/dist/scale-model.html` (not committed; the artifact is the published copy). `--check <saved page>` asserts it is byte-identical to a saved copy of the live artifact |
| `model/import_page.py` | a saved page split back into `src/` and `data/`; run once (from version 90) and only again if the page is changed outside the build |
| `smodel/` | the library every edit takes: `page` (load, save, grids, height and water encodings, `legacy_px`), `geom` (masks, smoothsteps, river strokes), `terrain` (mountains, humps, cuts, levels, perched lakes, weathering), `climate` (reclimate, lapse, lake rain), `paint` (relight, retint, repaint, desert and climate repaints, river paint), `rivers` (water books, routing set-up, tracing, channels, route and carve), `hydro` (runoff, fill-spill routing), plus the 5.0/5.1 planetary passes (`volcanoes`, `east_abyss`, `tier1_biomes`, `tranche2_biomes`, `tranche3_biomes`, `biome_transitions`, `nw_expansion`, `river_names`) |
| `tests/test_smodel.py` | smodel against the scripts it was lifted from, on the live data, plus vent-peak and weather checks |
| `extract_region.py`, `build_425_master.py` | the live tools: they read a saved page or `model/data`, through smodel |
| `history/` | every past edit's script and report (4.11 to 4.24), frozen as the record (`history/README.md`) |
| `tides/` | the tidal calculator: `bake_tides.py` solves the tide over each sea basin and writes `model/data/tides.json`, which `core/water/tide` (`KTIDE`) reads. Rerun it after an edit that moves the coast or the sea floor (`tides/README.md`) |

The data's rasters and how each map mode on the page draws from them are in `BRIEF-GEMINI.md` ("The grids and the
rasters", "How each map mode gets its picture").

## Making an edit (from 4.24)

1. A new script `edit_4xx.py` in this folder: `D = smodel.page.load()`, change `D` with smodel, `smodel.page.save(D)`.
   It edits `model/data/` in place, so the git diff shows what moved; the script and its report are the record (move
   them to `history/` when the next edit lands).
2. `python3 tools/scale-model/model/build.py`, look at the page, publish it to the artifact's URL, and commit
   `model/data/`, `model/src/` (if the page's code changed), the script and a section here. Since 5.1 the page is
   20.8 MB, over the artifact's 16 MB page cap, so publish the split copy: `build.py --split` writes `model/dist/split/`
   (`index.html` with `const DATA = {}`, and `data-1.js`, `data-2.js` that fill it, each under 12 MB). Publish
   `index.html` with the two data files beside it; version 91 (2026-11-09) was the first. The single-file
   `dist/scale-model.html` stays the build's reference, byte for byte.
3. A change to the page's code is an edit to `model/src/`: rebuild, and the data is untouched.

Heights decode with the data's own `lo`/`hi` (`smodel.page.heights`). The history scripts hard-code `LO, HI` = -2,600,
17,100: wrong since 4.23 raised `hi` to 27,000 m, which is why they are not run on the current data.

## Pitfalls and tips (from the 2026-12-03 knowledge sweep)

**Merges and re-runs.**
- **A merge can silently drop an edit.** Rasters, `model.json` and the one-line `defRegs`/`defSetts` in `51-region-store.js` and
  `60-settlements.js` take one side whole: 2d5c038d0 (and d2fb77100) lost edit 44 and the 5.1e45 benches that way (repaired
  3adc14964: cell-by-cell raster repair, a by-id three-way merge of record lists, a separate key). After any merge that touches
  `tools/scale-model`, check each raster against both parents (`git rev-parse <rev>:<path>`) and the edit ledger against the
  rasters, or re-run the edits.
- **To prove a merge kept the other side's edit**, diff the other side (T) against the merge base (B) and compare ours (O) only at
  those cells: `(B != T) & (T != O)` must be empty. Battered Isle's replay of edit 45 matched on all 280 `h.png` cells (47543c55d).
- **Two sessions re-running the same edits on different bases agree to within ±1 raw unit** (83 h cells, about 0.3 m). Take one
  side's rasters and names whole rather than mixing (7049884f7).
- **Model keys collide when two branches number edits independently** (`edit_545_benches` against `edit_545`; the benches script
  reused the volcano edit's run-once key). Give a re-run a key name and never reuse a number. One model key per raster edit
  (`edit_545`, `edit_545b`) so it runs once and tests can branch on it; records need no key.
- **`51-region-store.js` stopped parsing after a hand merge** (the edit 44 block lost its `localSave(); }`; fixed 7049884f7 on
  `claude/abora-1203`, on `godot-unity` once that line lands): run `node --check` on it after every merge that touches it.
- **test_smodel section numbers clash across branches** (34/34b, 36-39): renumber when merging; grep for duplicate `# ---- NN.` headers.
- **A peer renaming things mid-edit**: keep every name in one table in the script; `git checkout -- model/data model/src` and re-run
  the deterministic edit; never hand-patch its output.
- **Doc copies keep stale coordinates after a re-run** (Grēṭ-Āil moved ~8 km N in the 11-23 re-run): grep the docs for old
  coordinates and derived distances after any warp.
- **Find the commit that moved terrain** by decoding `h.png` at each revision (`git show <rev>:tools/scale-model/model/data/h.png`)
  and comparing a feature's cells (bisected the Rim Post to 9debd70f7).

**Writing an edit.**
- **A "patch of changed cells" has holes** (`knoll-patch.json` holds only the 295 cells that changed; edit 45 left a pit at the Rim
  Post, 1,296 m against 1,579 m). Restore a feature whole: take the connected component over a height in the source revision and
  compare every cell (edit 45b).
- **A warp carries unlisted sites along** (`edit_517_vale_ring.py` keeps ground only for the pins in `KEEP`; the Rim Post, a relay
  in Beacon's layout, moved 8 px). Before a warp, list everything other builds stand on (`settlements/*/ground/*.json`, layouts
  with relays or posts) and re-check after.
- **Tests pin features at a warped spot** (the edit-17 lake check reads the volcanoes at `EVR.Warp.forward()`): gate such checks on
  the per-edit model key (`D['edit_545']`); don't edit the old check away.
- **A closed outline collapses under RDP** (first point == last point gives ab = 0): split the ring at its farthest point and
  simplify the halves.
- **The search box leaks into a traced region** (Hill Talei's mask ran to the box edge): cut with a ragged limit line and assert
  the neighbours fall outside. The recipe: mask (polygon ∩ height ∩ ragged sin limits), contourpy, split-ring RDP, assert pins
  inside and out (`edit_543_ehighlands.py` `trace_region`).
- **A least-climb route is not a lava tube** (Dijkstra detoured to 111 km for 74 km asked): take the direct line and record the
  depth under the rim.
- **A distance-based request can miss the ground it means**: "15-19 km north" of Erehwon landed on an island, not the shore. Check
  it against the model before passing it on as an edit.
- On 5.1 the height grid is 1:1 with map px (`w = fullW = 1821`): `E[py, px]` needs no `gpx`.
- `edit_532_sw_wall_trigemini.finish(D, E0, En, W1, whas0, wlev0, whas, wlev, empty, empty, seed)` is the whole follow-up for a
  raster-only height edit; `rivers_downhill` goes before it.
- Flatten a bump between fixed edges with a membrane: Jacobi on the zone mask, edge held, plus ±35 m seeded relief
  (`edit_545_rim_volcano.py`).
- Before writing pins, probe each spot: ground, Köppen from `c.png`, rain from `p.png`, the regions holding it, the 3 nearest pins
  (with `SETT_ADDED`/`SETT_MOVED`). (`tools/scale-model/probe.py` does it, all but the rain.)
- Pins with no fitting `SETT_TYPE` take the nearest (works -> outpost or village, necropolis -> ruin).
- When a site moves, scale its linked costs (edit 47: caravan leg N6 40 -> 65 km, cost 65 -> 106) and re-check forts and towns
  against the new polygon edge.

**Marks, rivers and lakes (edit 51, 2026-12-07; `edit_551_erehwon_rivers.py`).**
- **A mark on xs01's drawn map is in drawn metres** (`openworld/xanadu-sphere`): `world_map`'s forward map of real metres, a warp
  round the town anchor, not a linear scale. To get model px, invert `W.forward` by Newton's method from the linear guess
  `anchor + (d - anchor) * WM.K`, with a 5 m finite-difference Jacobian, to 1e-3 m; then `px = 960 + x/2000`, `py = 1540 + z/2000`
  (`drawn_to_px()`). Check the result against a known feature (a river end, a town pin) before using it.
- **A natural river: let the land choose.** Priority-flood with flow accumulation over a box; trace downhill from the source,
  breach each hollow at its spill point and make it a silted lake whose surface is the outlet's bed; measure the cut as the real
  lowering of the course's cells (`natural_river()`, `drainage()`).
- **`T32.valley()` floors only the course points, not the cells under them**, so course cells can stay above the bed: stamp the
  bed into every course cell after (`channel()`). Stamp with the bed of the course point nearest the cell's centre, not the
  minimum bed per cell (that gave phantom over-cuts of about 100 m on steep reaches), and read the land bilinearly
  (`map_coordinates(order=1)`), not as the minimum of a 3-point mean.
- **A river re-routed into another's head** leaves the head cell under its new upstream bed (Swīt's head under Solṭ's 123 m bed),
  and edit 50's ensemble check fails: set the receiving river's `bed_m[0] = min(old, upstream bed[-1])` and assert it stays above
  `bed_m[1]`.
- **Add a lake by setting `whas`, `wlev` and `W1` together** for its cells, then `T32.finish(...)` with those arrays; one of the
  three alone leaves the water and the level out of step.
- **Distances from px: one cell is 2 km.** Compute them; an eyeballed "about 4 km" was 11.8 km.
- **Re-cut after a model edit:** `cut_site.py <region>` (it keeps the pinned `origin_px` from SITES.json), `core/world/bake_sites.py
  <region>` and again with `--resources`, `tools/build.py openworld/<region>`, then every settlement that reads the region
  (Lightwall reads `xanadu-lake-shore`). Commit the data apart from the pages, so a session baking from the data can start before
  the GPU verifies finish. An edit's hand-off lists the regions to re-cut: xs01's X1 bake lays `xanadu-lake-shore`,
  `xanadu-north-shore` (500 m) and `xanadu-oidong-highrift` (1 km) over the model, so an edit inside them is hidden by the old
  rasters until they are re-cut.

**Drawn heights and sightlines (edit 52, 2026-12-08; `edit_552_alph_gorge.py`).**
- **xs01's heights are drawn too**: version c about Lake Erehwon, `drawn = -520 + (real + 520) / sqrt(30)`. A drawn request
  (a floor at -657, a 30 m clearance) is about 5.5 times as much real height: the dam's foot at drawn -657 is real -1,270, a
  30 m drawn clearance is 164 m real. Convert with `E552.real()` / `E552.drawn()`.
- **Horizontally the drawn map is 1:K only roughly along a bearing**: the Theodiga-Qiblai line is 1:25.6 (77.9 drawn m a px), so
  "700 m drawn" was 9 px (18 km real) and a "300 m" notch floor 3.8 px wide. Measure it on the line (`drawn_per_px_along_line`
  in the report), don't take K.
- **Both maps are affine over a short reach**, so a straight drawn sightline is a straight real one: check it on the model with
  `E552.sightline()` (ground read bilinearly, eye at the drawn ground plus 2 m) before the drawn re-bake.
- **The observer stands on a slope rising toward the target**: a gorge straightened onto the line is not enough; the ground
  between the lookout and the gorge's bend also stood over the line (edit 52 cut a 9-cell terrace `SIGHT_MARGIN` under it).
- **xs01's drawn ground averages real ground over 480 m** and holds a river's drawn bed at most 8 m under it: a one-cell-wide
  gorge floor reads too high. Give a floor that must hold a drawn height a flat half-width of a cell or more (`FW`).
- **A dam's face is a cut that stops at the axis**: lower only the cells downstream of it (`carve()`'s half-plane), so the arm
  upstream keeps its bed and the step is the face.

**Tests.**
- Build the page first (`python tools/scale-model/model/build.py`), then run test_smodel: the tests read the built page.
- test_smodel's output is buffered: an empty log is not a hang. Wait, or run `python -u`.
- test_smodel is memory-hungry and died of low memory beside parallel agents: run it alone. A Hill Talei failure was data
  differing between branches, not the check code. Under concurrent Chromium verifies free RAM fell to 0.5 GB and it died again
  (edit 51): check free memory first, and run it beside at most one or two verifies.
- **A one-cell dam is a weak negative for "the river runs"**: the water goes round it and the faulted copy still passes. Dam the
  whole width of the course (5 columns for edit 51).
- **Find an edit's lake by level, not by connected label or a fixed window**: labelling the `whas` cells kept one piece of a lake a
  higher cell splits, and a ±6 window missed column 800 (section 42; fixed in befdd2c25 on `claude/map-edit-51-erehwon-rivers`:
  the `whas` cells within ±10 whose `wlev` is within 1 m of `lake_m`, 24 of 24). Edits 46-50's lake and floor checks, and openworld
  lake extraction from `whas`, may share the fault.
- **A later edit through a hashed window changes its hash**: edit 51's stream crosses edit 50's isle window, so that check takes
  the new hash when `D.get('edit_551')` is set (befdd2c25). Every section that hashes a window needs the same when an edit
  crosses it.
- In a skip-smudge worktree edit 44's test crashes reading an LFS pointer: `git lfs pull` that file (`model/data` is not in LFS).
  The file is `godot/data/oidong-valley/region/model_base.npz`
  (`git lfs pull --include=godot/data/oidong-valley/region/model_base.npz`); rebuilding oidong-highrift and Lightwall after an
  edit needs `tools/lfs_needs.py <build> --pull` first.
- **Edit 44's checks know nothing of later edits** (OPEN, sweep 2026-12-08): "only land inside the Oidong Valley polygon moved"
  and the rain check (`tests/test_smodel.py:1145-1149` and `:1166`) fail for any later edit inside edit 44's base window. Edit 52
  excluded its own changed box (and the box grown by 6 cells for the rain check) on `claude/map-edit-52-alph` (0e7cd61ea); the
  next edit in that window must add its box too, until the check excludes the union of every later report's `changed_box_px`.

**Edit method notes (edit 52, sweep 2026-12-08).** The edit itself (5.1e52, the Ālph's gorge below Theodiga's dam) and its
"Drawn heights and sightlines" section are on `claude/map-edit-52-alph`, not on `main` yet; next key 5.1e53.
- **Margin for a drawn map's averaging**: xs01 averages real ground over 480 m, and a river's bed sits at most 8 m under the drawn
  ground. Give a floor a flat half-width of at least a cell (1.2 to 1.9 px there), and expect a sightline to lose about 20 m drawn
  (the model's +55 m became +31.9 m on xs01's map): aim for about 50 m on the model to get 30 m drawn.
- **Sightlines**: check them on the model as a straight line in real space (both maps are affine over a reach that short), with a
  negative (the same line swung aside must be blocked); skip the eye's own slope (xs01 started 150 m out).
- **Carve safely below a dam**: lower cells only, and only on the downstream half-plane of the dam axis, so the face stays a sharp
  step. Assert that drainage runs through the notch to the mouth, the lakes are unchanged, the held points are kept, and no new
  closed hollow appears.
- **Rewriting a river record**: keep the record's own points upstream and shift its length by the change in km; don't recompute the
  length (the convention differs).
- **A before/after script** diffing Erehwon's cells, the water raster, raised cells, a monotonic bed, the drainage end and the pit
  count in the box found every regression early.
- **`tools/reach.py` on `h.png` and `rivers.json`** gave 22 build commands; all rebuilt byte-identical but their `build-inputs.json`.
- **`E51.held_cells(setts)` filters by E51's own HOLD list** (OPEN; `edit_551_erehwon_rivers.py:215`): another edit passing its own
  pins gets nothing back (edit 52 wrote its own `held_of()`). Make it take the pin list before another edit imports it.
- **Merging two sessions' edits** (the integration round, 2026-12-08: xs01 carried edit 52 by one cherry-pick): compare bytes,
  not text. Where `main`'s `tools/scale-model` files equal the branch's own base edit's (`git rev-parse HEAD:<f>` against
  `<edit51>:<f>`), take the branch side whole; a region's data and plan re-cut from that edit go with it; README, test_smodel and
  `.gitignore` conflicts that are two independent additions resolve as a union. `git cherry` still lists edit 52's three commits
  as unmatched after a squashed cherry-pick: check with `git diff HEAD claude/map-edit-52-alph -- tools/scale-model <region dirs>`.
**Open (2026-12-03).**
- Re-running `smodel/volcanoes.py` reverts edit 43's tube: it writes `tube_lesser_06` in legacy coordinates (`volcanoes.py:1056`;
  `model/data/tubes.json` is live). Move the record or mark `volcanoes.py` history-only.
- `openworld/pinnacle/data/region.json` holds the old `tube_lesser_06` until pinnacle is re-cut. There is no works, shrine or
  necropolis `SETT_TYPE` (`60-settlements.js:5`), and kaolin is no `kits/resources` node kind.
- Suspected: every raster edit re-encodes `st.jpg` and `t.jpg` through `P.jpeg_like`, so painted maps may degrade over 40+
  edits. Check by diffing an untouched region across 10 edits. `knoll-patch.json`'s note is misleading (a no-op only after 45b).

## History

How the page got here, edit by edit. The scripts named below are in `history/`; the working-folder steps describe how
they were run at the time.

Working folder: decode every base64 raster from the 4.9 page (`orig.html`) into `<key>.png/.jpg`,
export the regions collection from the artifact's database as JSON, then:

1. `inner_wall_smooth.py 50 6`: soften the Inner Wall's outer flank, about 50 km either side of
   the 'Inner Crater' outline (writes `old_e.npy`, `new_e.npy`). Save `new_e.npy` as `e411.npy`.
2. `features.py <regions> <mesa ids>... --bay <id> --isles <id> 0.2`: weather the mesas in the
   given regions, carve the Bay of Voth off the Ring Sea, and raise geyser islands over 20% of the
   West Ring isles' water (heights, water, levels, geysers, masks).
   For 4.13, save that pass's outputs as `e412.npy`, `water412.npy`, `whas412.npy`, `wlev412.npy`,
   `feat412.npz`, then `features2.py <regions> --water <id> --flatten <id> --border <id> 80
   --join <id>`: region 42 to shallow sea, region 41's plateaus lowered, the cliff on Crag Men's
   northern border eased (80 km either side), Spice isle joined into one landmass.
   For 4.14, save 4.13's outputs as `e413.npy`, `water413.npy`, `whas413.npy`, `wlev413.npy`,
   `feat413.npz` (and its island geysers as `geysers413.json`, copied back to `geysers_new.json`),
   then `features3.py <regions> <4.13 page> --bridge <id> 485,520 575,504 --geysers <id> 5`: the
   land bridge from Spice isle to the volcano (checked connected), and geysers on land placed far
   from every vent and well inside the region (`geysers_land.json`).
3. `assemble.py 4.14 out.html`: write the heights and water, re-shade the textures to the new
   relief, paint the islands from East Ring Isles donors and the bay from the sea, update zones,
   climate class and temperatures, add the geysers to `vents`.
4. `patch_ui.py out.html final.html`: political / geographic / biome region layers, the tabbed
   list, the layer switch on each region, and labels along long, thin regions.

Everything is deterministic (fixed seeds).

## 4.15 to 4.19: `edit_heights.py` (Oct 2026)

`edit_heights.py <4.14 page> <regions.json> <settlements.json> <out page>` edits the 4.14 page in one pass and writes
`<out>.report.json` beside it:

1. **The lakes.** A water body standing more than 600 m over the lower quartile of its shore is lowered to it, unless
   the model records its outlet (`DATA.outlets`, a lake over falls). 4.14 held five such pools in and north of the
   eastern abyss (levels 0, -50 and -900 m over a floor near -2,300 m); 366 cells.
2. **The eastern abyss as an escarpment** (the owner: like the Inner Wall's inner rim). Round the abyss's floor, each
   rim cell is placed between the floor's and the plateau's level there and its share of the rise sharpened: the
   plateau runs level to the edge and drops within about one cell. Steepest step 1,192 -> ~2,400 m per 4 km cell.
3. **The valley of Yuni**: ranges of ridged noise flank an axis from Yuni to the north-west (peaks to ~4.5 km), closed
   by a head ridge south-east of the city; the valley floor stays near 650 m and opens north-west toward the abyss.
4. **Mountains in marked regions** (4.16): every region named in `MOUNTAINS` is filled with ridged peaks that rise from
   its edge to its middle and join the land by the higher of the two. 'Region 61' (the owner's, the valley of Yuni's
   south-eastern head): peaks to ~4.7 km.
5. **4.17, from the owner's marked regions:** `GENTLE` ('east rim', 'Region 64') keep the gentle drop they had in 4.14
   (no escarpment there); the valley of Yuni's mouth runs down its axis to the abyss's floor in one long ramp;
   `HUMPS` ('Region 62') raises the abyss's floor ~750 m into a saddle between the basins north and south of it;
   `CUTS` ('Region 63') cuts the region to the floor (-2,330 m) with a salt lake (-2,305 m) at its middle, a gentle rim
   round it, and its climate class and zone set to abyssal desert and salt basin (the lake: abyssal salt lake).
6. **4.18:** `LEVELS` ('passage') brings a region to an average height (+200 m) with its relief softened and its edge
   blended on every side; then **rain, climate class and zone are recomputed** wherever the heights changed (`reclimate`).
   The generator that made them is not in the repo, so a changed cell takes them from the unchanged land cells most
   like it nearby (place, height, windward slope under the north-west wind, mean temperature: 12 nearest, weighted),
   the rain smoothed and the classes majority-filtered so new ridges are not banded; the rain and climate maps (`rt`,
   `ct`) are repainted where they changed (each pixel scaled by its new colour over its old, keeping the shading).
   4.18 recomputed 18,362 cells; 7,945 changed class.
7. **4.19:**
   - **The class follows the cell's own climate.** 4.18 voted the class apart from the rain, so 885 cells took a humid
     rain (over 1,000 mm) under the abyssal desert class: half inside Region 63, whose cut forced the class but kept the
     rain the land had before. Now a cut's rain is the dry abyss floor's (the median of XW within 40 px, ~220 mm, eased
     4 px into its edge), and each recomputed cell takes its class from its nearest twins in climate (rain, the mean,
     warmest and coldest temperatures, air pressure), only among classes whose 2nd to 98th percentile of rain it falls in.
     A cut's forced cells are no twins. No majority filter on the class (the climate decides it). XW over 1,000 mm: 0.
   - **No edit raises an existing lake's bed:** uplift is taken off the lakes and eased back over 2 cells (the valley's
     north-east range had run its toe into the lake at Locus, lifting 16 cells to +300 m under water at -2,400 m).
   - **Rivers (`RIVERS`):** routed by least cost over the edited heights (climbing dear, low ground cheap) from a source
     to the water cells of a lake (`to`: a region's lake, or `('near', <settlement>)` the lake nearest it), the bed carved
     40 m deep and falling all the way, the banks eased; drawn on the satellite and relief maps along a smoothed,
     gently meandering course; written into `DATA.rivers` (`name`, `px` the course in map px, `to`). The Yuni river:
     from the valley's head (730 m) past Yuni, down the mouth's ramp and into the lake at Locus (-2,400 m).
   - **The region tool (`UI_FIXES`):** `importCityRegions` never closed, so the settlements' hover sat inside it and
     every pointer move threw once it had run; and region handles were picked by ray against spheres a few pixels
     across. Now the function closes, handles are picked in screen space (the nearest within 16 px, the camera's
     matrices refreshed first) and drawn twice the size. Tested in a browser: a drag started 9 px off a corner moves it
     and saves.
   - Heights are clamped to the format's range when written (a carve below -2,600 m wrapped to +17 km).
8. The painted images are re-lit where the heights changed and the temperatures lapse-corrected. The climate class and
   zone rasters are recomputed since 4.18 (step 6).

Publish the result to the artifact's URL (strip the document skeleton the read returns: everything before `<title>`
and the closing `</body></html>`).

## 4.20: `edit_dams.py` (Oct 2026)

`edit_dams.py <4.19 page> <regions.json> <out page>` edits the **4.19** page (not 4.14: it is the next stage, as
`features2.py` followed `features.py`) and writes `<out>.report.json` and `<out>.heights.npz` (the heights before and
after, the old lakes, the dams) beside it. It imports `edit_heights.py`'s helpers (relight, reclimate, repaint).

The owner's north basin (the regions 'dam 2', the east lobe, and 'dam', the west lobe, in "n semiarid"): the Ancients
held two lakes there behind dam arcologies, and in the war that ended them the east dam burst first; its surge
overtopped the west dam, which burst into the long-lake trough and the NW lowlands. The model is the land today:

- **The notches** (`DAMS`): each dam's pass is cut to its foot (lake level + 50 m freeboard - the dam's 250 m), the
  floor ~12 km wide over the pass's own floor, the walls eased on the pass's sides only; beyond the crest the flood
  channel falls until the land falls below it. East dam: lake 1,050 m, pass 1,335 m cut 485 m. West dam: lake 900 m,
  the southern saddle (1,160 m) cut 460 m.
- **The rims:** with the dams standing, every other way out of each lake (to Korona's trenches, the other lake, the
  lowlands) is closed by smooth bumps at the saddle the flood finds. 4.19's east lobe spilled to Korona at 370 m: two
  ridges on its Korona side (~80 km and ~50 km) now stand at 1,120 m.
- **Checks** (asserted): each lake holds with its dam standing and drains through its notch to the foot without it;
  the east lake's breach (~11,500 km³) raises the west lake ~240 m, over its dam's 50 m freeboard.
- **Data:** `DATA.palaeolakes` (each old lake's level, area, volume), `DATA.dams` (site, crest, foot, the cut),
  `DATA.floods` (each breach channel's course in map px and its bed). Rain, class and zone are recomputed where the
  heights changed (4.18's `reclimate`); the channels are tinted as scoured rock on the satellite and relief maps.
- Everything outside the `DATA` line and the version label is byte-identical to 4.19 (checked).

The scablands' own landforms (coulees, dry falls, potholes, current ripples, gravel bars) are under one 4 km cell:
they are for the open world to carve along `DATA.floods`, not for the model.

## 4.21: `edit_rivers.py` and `hydro.py` (Oct 2026): the rivers

`edit_rivers.py <4.20 page> <regions.json> <settlements.json> <out page>` audits the valleys (nothing may flow uphill)
and designates every river and dry valley with its flow and size, for the open world to place. It writes
`<out>.report.json` (the audit) and `<out>.rivers.png` (the network over the relief map) beside the page. Deterministic;
about five minutes. Run it twice: the second time with `--rain <the first run's page>`, so the rivers run on the
rain recomputed for the land they cut (4.21: passes 2 and 3 agree to 0.08 mm on average). The 4.21 audit is kept as `rivers-4.21.report.json` and `rivers-4.21.jpg`.

- **The water** (`hydro.py`): runoff from rain and the mean temperature by Turc's balance (`L = 300 + 25T + 0.05T^3`
  also taken as open water's evaporation). The airless rim gives nothing; ground whose annual mean is under -10 C
  carries ice, not rivers.
- **The water books, basin by basin** (the owner: a crater sealed by a mostly airless rim, the ocean to the north-west
  its only outside moisture; the eastern basins walled by airless mountains and very dry). The map is cut into basins
  along ground over `BARRIER_M` (5 km: moist air does not cross it). The crater, which touches the ocean, may rain what it
  evaporates plus the rain within `IMPORT_KM` (300 km) of that ocean (~6,300 m3/s); Turc's L alone left ~19,700 m3/s
  over that, so L is scaled until the books close (x1.27). Every other basin is sealed: it may rain only what it
  evaporates, and where the model's rain is more (its generator brought moisture over the rim) the rivers run on less
  of it: the rift 83%, the eastern crater ring 32%, the NE plateaus 42%, the SE plateau 6%. The painted rain map is
  left as it is. Before this, the surplus filled the closed basins (the rift's seas rose 400-1,200 m).
- **The dam lakes settled** (`SETTLE`; the owner: the dams in the north basin held lakes at distinctly different
  heights; the east dam burst first and broke the west one; today the lakes are not joined, and a river runs down each
  breach channel). The model drew all three at 0 m. Each one's water is taken away and the land routed again, and it
  stands where its water settles, in its own basin: the east lake at -64 m (14,568 km2), the west lake at -85 m
  (4,059 km2), the long-lake trough at 426 m (28,494 km2); asserted not joined. A river runs down each breach: 42 m3/s
  from the east notch (838 m) into the west lake, 13 m3/s from the west notch (688 m) into the trough.
- **The western lakes drain to the Ring Sea** (`OUTLETS`; the owner). The western ring catches the ocean's moisture and is
  closed below 957 m, so its two great lakes rose and joined. Each now has an outlet gorge, the course that cuts the
  least ground, its sill at the lake's level (a hollow on the way fills as part of the lake), its bed falling all the
  way, its walls eased half down. The SW lowlands' lake: 200 km to the Ring Sea, cut through 152 km, at most 627 m deep.
  Ancient's Valley's: 180 km into the SW lowlands' lake, at most 476 m deep (without it the lake rises to ~870 m). Both
  stand near their drawn level (-8 m, 22 m) and run out: the great river down the SW gorge carries ~5,700 m3/s. The
  gorges are written as `DATA.outlets` (course, bed) and shaded into the satellite and relief maps.
- **The Iron Republic's lake** (`RESHAPE`; the owner: back to around its drawn size). The model draws it at 3,600 m over
  almost all of its shore (149 of 156 shore cells lower, down to 2,175 m): its outline lies across a deep trough and up
  its sides, so no single level and no staircase of lakes fits it, and left to its water it shrinks to 2,880 km2. It is
  kept to its drawn outline (7,171 km2) at 2,400 m: the bed under the outline is deepened (a glacier-scoured basin, by up
  to ~1,200 m, all under water), the 8 shore cells under 2,400 m are raised as rock bars (by up to 245 m), and its
  outlet is cut by `OUTLETS`: 256 km to the Ancient's Valley lake, through 164 km at most 293 m deep (round a settlement). The river that
  leaves it, *Kaskejt Rivr*, carries ~880 m3/s.
- **The NW lowlands' lake** (`OUTLETS`, `SETTLE`; the owner: it must not rise and drown the river valley north-west of it).
  Closed and gaining ~1,400 m3/s, it would rise ~300 m. Its outlet runs 352 km north-west to the ocean at the map's edge
  (only the edge ocean is its target: to the Ring Sea or the Ancient's Valley lake it would cut the north basin's rims or
  join the lakes), cut through 332 km at most 582 m deep. Drawn at the ocean's own level, a gorge from it is an arm of the
  sea, so the lake stands at 50 m (its hollow holds 28,762 km2 there, against 28,345 at 0 m) and the bed falls evenly to
  just over the ocean's level, never under it (`cut_channel(..., floor)`; the ocean cell at the mouth, drawn as water
  over 109 m of ground, is lowered under it, or it dams the gorge). The lake settles at 46 m (26,985 km2, drawn 26,408)
  and *Farside river* runs out of it, ~1,430 m3/s.
- **The west bed's second lake** (px 325,120; checked 2026-10-20, not in `SETTLE`): a closed hollow in the west lobe's
  old bed, drawn at 0 m over 2,534 km2. Settled on its own water as `SETTLE` does (its drawn water taken away, the land
  routed again on the 4.21 page) it stands at +1 m over 2,615 km2, fed by ~26 m3/s: the drawn level holds, so no edit.
- **The Hyperjungle's lake** (`OUTLETS`, `SETTLE`, `SHALLOWS`; the owner: smaller, off the Empire of Iziz's core). The
  model draws it at -1,160 m over 8,053 km2 with no shore on its west, straight over the salt lake's depression on the
  Iziz plain (down to -2,435 m, under the Ring Sea's level). Its water settles with the depression's as one lake; at their
  pass (-1,393 m) it would stand over Iziz (-1,423 m), so an outlet at -1,495 m runs 200 km to the Ring Sea itself, round
  the depression (an outlet bound for the Ring Sea never crosses dry ground under the sea's level, and no outlet runs
  through a settlement). Then its bed under less than 200 m of water is raised to land, 10 m over the level and rising
  inland (5,487 km2): 7,525 km2 stay at -1,499 m, against ~14,700 shown before (the lake and the salt lake together).
- **The eastern abyss's floor rebuilt** (`ABYSS_LAKES`; the owner: scattered long, snaky lakes, about as much water). The
  floor is a chain of pits between sills 1-3 km high. Its drawn lakes (all but the lake round Locus, where the Yuni river
  ends, which stays) are taken away and the water routed: it settles over 9,193 km2 (a basin whose lake balances under
  its brim holds only that lake; joined water stands at one level). Each of those lakes is laid out
  again in its own basin as a winding lake of its area x 1.15, along the basin's long axis and swinging across its width
  (seeded, deterministic), its bed cut 120 m under its level (cuts up to 490 m), its walls kept over it, the rest of its
  old bed filled to just over the level and falling to it, then blended into the ground round it; three with no room
  stay as they settle. Old lake 18's moat round its island is joined to the lake north of it (`merge`, the owner): at
  that lake's level (-1,817 m) the moat's basin round it and the island's flanks are filled over the level (up to 734
  m), and a channel cut between them; together they balance at -1,915 m over 1,813 km2. In all 6,642 km2 of old beds
  filled; routed again, 8,760 km2 of water in 19 lakes (1,091 km2 off the troughs). The old beds are repainted on the satellite and relief maps from the land
  round them (`inpaint`), so no old shoreline shows. Lake 18's saddle gorge and the settling of the lake north of Locus
  went with the old floor.
- **The rivers west of the abyss run into it** (`ABYSS_WEST_KM`, `ABYSS_CUT_M`; the owner). Every closed hollow on the
  plateau within 300 km west of the abyss floor with at least 2,500 km2 of catchment is cut through to the floor from its
  own floor (`cut_channel`), where that cuts no more than 600 m (as deep as the western outlets): 21 hollows, 1,432 km cut,
  at most 566 m deep. Two are left (`abyss_left`): px 963,170 (806 m) and px 811,290 (1,327 m).
- **The routing:** the Ring Sea (-1,500 m) and the oceans at the edge end flow, and so does every lake the model draws
  below its own spill (as drawn). Every other hollow fills and spills, unless what reaches it is less than its full lake
  would lose: then it is endorheic and its lake stands where the two balance. A hollow whose only way out is over frozen
  ground is closed; if it still gains water it is flagged `unbalanced` (its surplus is the owner's to settle).
- **The audit and the fix:** courses are traced (a river: mean flow 10 m3/s or more; a dry valley: 2,500 km2 of
  catchment carrying less). Wherever one climbs it is crossing a hollow the 4 km grid holds: no deeper than 150 m, the
  grid's (a gorge narrower than a cell), and the course is cut through, falling all the way; deeper, a river fills it,
  so it becomes a lake at its spill (`through lake`). Rounds of routing, cutting and routing again until no course
  climbs; then it asserts that every course falls (or runs level on water) from its source to its mouth.
  4.21: 418 rivers (48 over 100 m3/s, 3 over 1,000) and 445 dry valleys.
- **The Yuni river** keeps its drawn course and the routing is held to it. On the 4.20 heights it climbed four times
  (49, 135, 11 and 459 m: the escarpment's sharpening raised the lip above Locus after 4.19 cut its bed); its bed is
  cut to fall all the way.
- **Beast Riders** (the owner: its river basin lay partly below sea level, better rendered fully as river): the Ring
  Sea's narrow arms up its valleys (water a 2-cell disc does not fit, 517 cells) become land, and every dry cell of the
  region below the sea and joined to it (floors to -2,250 m) is raised to run down to the shore at 3 m per km; the
  painted maps take the land beside them, the temperatures lapse.
- **What the audit found and left** (the report's `lakes` and `basins`): 26 closed lakes gain water (the level-0 lakes
  of the west, the rift's terminal seas, the eastern crater) and would rise to spill; 26 lakes stand over their own
  shore; the south-eastern plateau gains ~1,800 m3/s and has no way out but over the 8 km rim (`unbalanced`): an
  outlet, a rain shadow or a large lake is the owner's call.
- **Data:** `DATA.rivers` (each: `id`, `name` (provisional: the smallest region holding most of it), `kind` river or
  wadi, `order`, `length_km`, `catchment_km2`, `q_mouth_m3s`, `width_m` and `depth_m` at the mouth (w = 4.5 Q^0.5,
  d = 0.35 Q^0.38; a dry valley's flash-flood bed 3 A^0.35), `to` (the sea, a lake, a basin or the river it joins),
  `settlements` within 12 km, and per vertex `px` (one per height cell), `bed_m`, `q_m3s`; the Yuni river's drawn
  course is `drawn_px`). `DATA.basins` (the endorheic and through lakes, `unbalanced` ones), `DATA.hydro` (method and
  thresholds). The page's readout gains a **river** row (the nearest course within 6 km: its flow and width). Rivers are
  painted on the satellite and relief maps, wider with flow.
- **Names** (`river_names.py <4.21 page> <regions.json> <out page>`, run after `edit_rivers.py`): every course lying
  mostly inside a region whose tongue is on record (`lore/tongues-of-krator.html`) is named in it: English words run
  through that tongue's regular changes (Vothic *Tzolt Rivrh* salt river, Izani *Rrivar Rreda*, Dalab *Folriba*,
  Tl'aai *Tl'aa Baatar*, Dasri *Wadi al-Jost*, Xanadui *Alph* for its greatest, Yuni *Saltie Rivvo*...), the word chosen
  from the course itself (salt where it ends in a salt basin, cold, swift, falls, long, red in a dry land, the
  settlement it passes) and then from each tongue's own pool. 317 of 854 named, each with `tongue` and `gloss`: the
  Scyvoi's in Boruntun (*Borun Gulusu*, *Madır Kiriki*; the polity and both 'crater drylands'), Screamer Country's in
  plain English, the caravans' (*Howling Gulch*); the rest keep provisional names (no tongue on record for their region). The list: `river-names-4.21.md`.
- **The lakes compared** (`lake_compare.py <4.21 page> <4.20 page> <out dir>`): the lakes of the model's own that
  the audit flags (no outlet at their level and gaining water, or standing over their own shore) have their water taken
  away and the land routed again; where it settles is each lake's answer (balances, fills and overflows, or drains
  away). Basin by basin, with the outlets and the settled lakes, 25 are flagged: 9 grow and 16 shrink (8,920 km2
  flooded, 38,344 km2 laid dry); the rift's terminal seas and the eastern basins' lakes balance. Its water books are on 4.21's
  rain over 4.20's water, as `edit_rivers.py` drew them: on 4.21 the NW outlet joins that lake to the ocean by water, and the books
  read off 4.21 would count it as ocean and import the rain within 300 km of it too (18,600 m3/s, not 6,300). The lake round Locus, left to its water, keeps 1,444 of its
  1,620 km2 (the abyss's rebuilt lakes hold what used to reach it in excess). Kept as
  `lakes-4.21.compare.json` and `lakes-4.21.diff.jpg` (blue both, orange gained, yellow lost); the swipe page is the
  "Krator Lakes in Balance" artifact. Nothing on the model page changes.
- **Region 65 lowered** (`LOWER`; the owner: down to the abyss's level, its edges smoothed). The region's ground goes
  down to the median of its floor (-2,319 m), keeping 4% of its height over it; the land outside eases down to it over
  4 cells (a smoothstep) and the band is blurred, so no step is left; nothing is raised. Its east side was the trench's
  wall (to +433 m): lowered by up to 2,642 m, 6,369 km2 by more than 10 m. It runs before the abyss's lakes are laid out,
  so its new floor takes part in them, and in the rain, rivers and climate.
- **The climate** (step 7): wherever 4.21 moved the ground or a water surface (the gorges, the raised and filled beds,
  the abyss's floor, the dried and settled lakes), the temperatures lapse with it (6.5 C per km) and the rain, climate
  class and zone are recomputed from the unchanged land most like each cell (`edit_heights.reclimate`, as 4.18-4.20
  did); the rain and climate maps are re-lit and repainted. The abyss's rebuilt floor takes its rain from 4.20's own
  lake effect over today's lakes (`lake_rain`; the owner: desert spits between the new lakes). On 4.20 the floor is
  wet beside its lakes (median ~1,460 mm within 4 km, half the wet abyssal class XA) and dry far from them (~200-450
  mm): the floor's rain is a dry background (4.20's rain on floor land far from its water) times the ratio 4.20's floor
  shows at each share of water within ~12 km, made monotone, over the final lakes; `reclimate`'s `force_rain` sets it
  before the class is chosen, so the class follows it. Land between the lakes now reads ~1,500 mm, 62% XA (4.20's own
  spits: ~1,690 mm, 57% XA). The lake effect feeds back on the lakes, so the build runs three times (`--rain`).
- **The Bowl's lakes in their own look** (`LAKE_STYLE`; the owner: all alike, with the rim). The Bowl's lakes grew and
  joined and laid an arm east; today's water there is painted as the Bowl's own 4.20 lakes were, the colour at each
  distance from the shore sampled from them: an ochre salt rim ~5 px inside the shore, a teal core, a pale salt flat
  ~8 px outside fading into the ground by ~14 px (`lake_style`; the rim narrowed on water too narrow for it, the fine
  texture kept), on the satellite and relief maps.
- **The Lake of Shim** (`CARVE`; the owner's to-do and the region's note, 2026-10-18). Carved in its outline (465 km2)
  as features.py carved the Bay of Voth, at the land's level there: the level of the water it opens into, the SW
  lowlands' lake (its lowest shore, so it holds), the bed 3 m under it at the outline and 25 m in the middle, the banks
  outside easing down to 25 m over it within 2 px. It settles with that lake (-9 m) as its north lobe at the outlet, the
  Shim river entering from the lake to the south and leaving north down the outlet's gorge; Shim (382,788) stands dry on
  its eastern shore.
- **Shallow beds the abyss's lakes spread over** (`ABYSS_LAKES['beds']`; the owner: regions 'lower' and 'lower2'). After
  the lakes are laid out, each region is brought down under the level of the largest lake beside it, 2 m at its
  outline and 15 m in the middle, and kept out of the old beds' filling; the water routed onto the floor then fills
  them as far as it reaches: 'lower' about half (the joined island lake balances at ~-1,804 m, under the bed's shallow
  edge), 'lower2' about three-fifths. The abyss's lakes hold ~10,400 km2 (from ~9,500). With the beds the lake effect
  settles more slowly: the fifth pass is kept (rain 0.13 mm from the fourth on average, 131 mm at most).
- **Dip Rivrh, Almua's river** (`NAMED_COURSES`; the owner, 2026-10-18, `settlements/almua/PLAN.md`). The coast cell within
  10 px of Almua (446,553) best drained into the Ring Sea is found, and its main stem traced upstream by catchment; a
  course already drawn down that valley takes the name if it reaches the mouth, else the named course starts below the
  last cell they share (its bed cut to fall 0.5 m a cell where a hollow is crossed). It is the outflow of the lake Drïm
  Rivrh runs through: 89 km from the lake (-1,500 m) to the coast at px 446.6,548.8, ~25,000 km2 of catchment and
  ~38 m3/s at the mouth, the course marked `name_fixed` with its gloss so `river_names.py` keeps the name.
- **The satellite map audited** (`sat_audit.py <4.21 page> <4.20 page> <out dir>`, kept as `satellite-audit-4.21.json`).
  Fixed from it: the water flag in the heights raster now follows the water (9,500 cells of the settled and new lakes
  were water only in the water raster; `extract_region.py` reads that flag); water paint on ground made dry where 4.21
  changed the land (the dried and filled beds, the lowered region, the sea's arms the Beast Riders' grading made land) is
  repainted from dry, unwatered land round it, 2,400 px new since 4.20 down to 400; and water laid where the map painted
  land (the settled, grown and new lakes) takes the colour of the lake paint round it (22,500 px), so with the water
  layer off the satellite shows today's shores. Left as 4.20 had them: ~2,500 px of water paint on dry land outside the
  edits (most round the Iziz plain's salt depression, and the Ring Sea's eastern shore) and 78 cells the heights flag as
  water and the water raster does not. The edited areas' edges are no sharper than the map's own (95th percentile colour
  step 12.7 against 16.0).
- `extract_region.py` now carries every river at its own width and depth with its discharge per vertex (`rivers`), and
  the dry valleys as `valleys` (beds without water); the escarpment is kept off the owner's drawn courses only.
  `openworld/little-demo/data` is still from 4.19: refresh it (its README) to place the rivers there.

## 4.22: `edit_422.py` (2026-10-23): six of the owner's edits, the rivers rerouted

`edit_422.py <4.21 page> <regions.json> <settlements.json> <out page> [--rain <page>]` edits the **4.21** page and writes
`<out>.report.json` and `<out>.rivers.png` beside it. Deterministic; about six minutes. Run it twice, the second time
with `--rain <the first run's page>` (4.22: the passes agree to 0.1 mm of rain on average; 6 water cells differ; a third pass is byte-identical to the second). The
4.22 report is kept as `rivers-4.22.report.json` and `rivers-4.22.jpg` (the edited places ringed). Everything outside the `DATA` line and the version label is
byte-identical to 4.21 (checked).

**The rivers: a reroute, not a rerun of `edit_rivers.py`.** `edit_rivers.py` is the 4.21 edit itself (it takes a 4.20 page
and hard-codes 4.21's grading, settling, carving, outlets and paint), so it is kept as 4.21's record and never run on a
later page. `edit_422.py` lifts its routing, audit and designation (the water books, the Yuni river held to its course,
rounds of routing and cutting until no course climbs, the check that every course falls, the records) and runs them on
the 4.22 heights and rain with none of 4.21's edits. Two things had to change for a page that already holds 4.21's
water:
- **4.21's through lakes stay open** (`through_cells`). Drawn now, `edit_rivers.setup` calls a lake closed when its
  basin spills far over it, which in a closed basin is every lake: the Rift spills at 7,121 m, so the Rift river (951
  m³/s), Folriba and the rest below a through lake vanished on the first try. 202,777 km² of 4.21's through lakes are
  kept as through lakes.
- **The sealed basins keep 4.21's rain scale** (`books_422`). 4.21's books were closed on 4.20's water; closed again on
  4.21's own new lakes every sealed basin's scale moves (the south-eastern plateau's from 0.06 to 0.23, and its hollows
  fill). Only the Catch is closed anew (below). The crater's evaporation is calibrated again, as 4.21 does: x1.239
  (4.21: x1.264).
- A course matching a 4.21 course (half of either's cells shared, or the same mouth) keeps its **id, name, tongue and
  gloss**; the great lake's outflow keeps *Chimes Riba* (`r005`) though its gorge runs round Chimes. 853 of 4.21's 864
  courses carry over; 17 are new (ids from `r864`; in a region whose tongue is on record named in it from
  `river_names.py`'s words: *Folbruk*, *Wifbruk* on the great lake's plain, *Diip Baatar* the Hyperjungle lake's outflow
  into the Ring Sea, 3,130 m³/s, which flows now that 4.21's lakes stay open); 10 are gone (the 4.21 Cut wadi, the
  Yeti's old wadis, a few small courses whose flow moved). DATA.basins: 4.21's records outside the edited places, and
  this routing's lakes in them. 497 km² of new water lies outside the edited places (small endorheic lakes the slightly
  lower evaporation lets stand).
- **The paint**: only the rivers whose course or stroke changed are erased (painted from the land round them) and drawn
  again (78 erased, 84 drawn); the satellite and relief maps are re-tinted where the ground moved more than 150 m
  (`retint`: each pixel scaled by the colour of unmoved land of its new height round it over that of its old), not only
  re-lit, so the Cut's mouth and the Yeti's floor lose the snow of the ground they were.
  **The satellite repainted for the new climate** (the owner, 2026-10-23: the Catch looked too green, "the Taklamakan is
  not this green"; then the Bowl): the Catch under 4.5 km (fading out by 5.5 km, snow kept) takes the median colour of
  the map's own land under 150 mm at its height (`desert`), so 4.21's vegetation round Stair and its olive floor go
  (25,242 px); the Bowl, where its rain rose, takes that of the land elsewhere of its rain, height and warmth
  (`by_climate`): its downwind shore turns steppe and savanna (2,426 px), Mantis's pocket, the south wall's wet foot and
  the salt flats round the lake as they were. Each keeps its own brightness detail, so the texture and the shading stay.
  Published as version 86.

**The six edits** (the owner's list of 2026-10-23; the plans hold the reasons):
1. **Pinnacle Rock's knoll** (px 755,351; `settlements/pinnacle-rock/PLAN.md`). Its rain within 12 km (a smoothstep over
   6 km more) blends to the median of its ring 18-32 km out, not the drier north, held in 1,100-1,400 mm: 643 -> **1,380
   mm** within 4 km (847 -> 1,380 within 12 km), the class following (Af and Am).
2. **The Cut** (`biomes/cut/PLAN.md`). The floor raised 600 m on smoothstep(lip, 0.35 lip) of the radius from px 460,302
   (the lip per bearing the crest of the walls, ~37-46 px): the floor's median -2,038 -> **-1,438 m**, ~1.92 atm; Dilihan's
   ground +136 m. **The north mouth**: the bowl's curved floor continued north to a **sill of 700 m on the lip's line**
   (px 460,262), the pass floor running on there, falling 30 m to the lowland slope at px 460,225, ~30 km wide there and
   widening into the bowl, the walls rising 220 m a px; the lip there stood 4,179 m (cut up to 3,674 m). The divide is at
   the lip, not at the lowland end: a floor sloping into the bowl from a sill at the lowland end took the ridge's north
   flank into the bowl (~6,000 km², ~100 m³/s) and its lake spread over most of the floor (4,000 km²). The mouth drains
   north to Jimjam's river; Jimjam's lake (~165 m) cannot reach the bowl. **The closed basin's correction** (x the
   raise's strength): the mean -2.5 °C, warmest month -3.5, coldest -3, the highs -4.5, the nights -1 on top of the lapse
   (-3.9 °C), so the floor reads **+31 (warmest +35, coldest +26, highs +40, nights +23)**, against 4.21's +38 (43/33). The
   bowl keeps 4.21's rain (~1,110 mm on the floor); the class follows the new temperatures (XA, XS, XV and Af by the
   lakes). The lakes settle by the routing: **two salt lakes, 2,663 km² at -1,456 m and 497 km² at -1,608 m**, endorheic under a spill of -383 m
   (asserted: the floor's water ends in the bowl; the mouth's floor stays under its sill). 4.21 drew 2,326 km² there: the
   cooler floor evaporates less. The rain map keeps a faint pale line along the sill's crease (re-lighting).
3. **The great lake at the Rift's western head** (`biomes/riftrim/PLAN.md`). The hollow inside 4.21's 1,312 m spill (8,791
   km², floor -2,028 m) rebuilt: a lake ellipse in its north-west against the north cliff, its shore at +300 m and its bed
   down to -275 m, and a basin plain rising from 310 m to 1,250 m at the walls' foot, its edge eased. The **outlet gorge**
   (`cut_channel`) runs 92 km from the lake across the plain, through a new notch just west of 4.21's (4.21 ground up to
   1,949 m cut to ~282 m, ~1.7 km under shoulders of 2.1-2.7 km), 7 km from Chimes, to the Rift trough's lake at -1,862
   m. Routed: **the lake stands at 298 m over 2,342 km², 573 m deep, a through lake at its sill** (asserted: it holds at
   its sill, no shore under its level off the gorge, and 943 m³/s leave it, 96% of the way down the gorge, to the Rift's
   lake). **6,449 km² of plain**: a mean of +16 °C (25/6), ~1,040 mm, Csa and Cfa. DATA.outlets gains the gorge.
   **Ledge** moved to the north cliff, px 165,1000 (1,638 m, over the water), in the settlements collection.
4. **The Yeti's central valley** (`biomes/nwouterwall/PLAN.md` section 1). Lowered 800 m by height alone (full from 5.8 to
   6.6 km, eased in from 4.4 km and out to the ranges at 7.4 km: the lowering keeps every height's order, so it makes no
   hollow; a smoothstep in from the trough's edge, the first try, left the lake at the range's foot lowered a third and
   closed the trough's ends into new lakes), faded at its box's edge: the trough's floor (19,622 km²) 6,303 -> **5,554 m**,
   ~0.80 atm. The sheltered valley's correction (summer +2 °C, winter -2): **mean -4 °C, warmest month +11, coldest -19**
   (4.21: -9, +4, -22). Rain stays the valley's (~125 mm). The frozen lake settles at **5,680 m** (449 km², a through
   lake): the ground is no longer frozen all year (mean over -10 °C), so the valley carries courses again, all dry valleys
   on its rain.
5. **The Bowl's lake effect** (`biomes/sedesert/PLAN-BOWL.md`). The abyss's method (`edit_rivers.lake_rain`'s table: the
   floor's background times the ratio by the share of water within ~12 km) with the lift damped to 0.22 for a
   hypersaline lake (a third gave ~590 mm, over the plan's 400-550), the water seen 4 px upwind (the north-west wind):
   within 20 km of the shore the downwind (south-east) side **251 -> 560 mm** (BSh, Aw), the upwind **220 -> 313 mm**; never
   under 4.21's, so the south-west shore's green pocket where Mantis stands keeps its Am and Aw (659 -> 864 mm in its box).
   The shore's highs -1.5 °C and lows +1.5 where water is a quarter of the ground round it. The Bowl's drawn lake (9,578
   km²) is closed as 4.21 drew it: it now receives 306 m³/s and would lose 251 more than that (`bowl_lakes`): it holds.
6. **The Catch, a closed basin** (`biomes/catch/PLAN.md` sections 3-4). Under its spill (6,150 m), faded over 20 km inside:
   rain by height, never over 4.21's under 3 km: the floor **298 -> 18 mm**, the foothills 251 -> 71, the inner walls take
   the table (~100-130 mm, 78 -> 115 median; 4.21's walls feed no river at all, and the plan asks ~30 m³/s), falling to
   nothing up the high walls; Stair's hot spot gone. The floor's warmest month +4 °C and coldest -3.5 (+30 -> +34, +9 ->
   +6). Its books: the rain it is given is its own (not scaled to what its land evaporates with no lake yet, 5.5%, which
   feeds no lake ever), the rest of the sealed basin keeping 4.21's scale; Turc's runoff is ~26 m³/s. The routing grows
   **a terminal salt lake at the lowest point, 738 km² at 318 m** (px 763,1062), and three more salt pans on the flat floor
   (497, 257 and 176 km² at 368-400 m), the flats drowned at their balance level by `hydro.route` (the plan's "a few hundred
   km²" would need the fans' losses the model does not carry); a few small tarns on the walls (3.6-6 km). They are painted
   in the Bowl's salt-lake look. Its courses are dry valleys and one stream (~13 m³/s): the oases are the open world's.

Left for later: the Lake of Shim's to-do (it waits on the Shim build), the Ancients' highways layer, re-cutting the
regions that hold the edited places (`settlements/pinnacle-rock/region/`, the Cut, the Catch), and refreshing
`openworld/little-demo/source/`.

## 4.24: `edit_424.py` (Oct 2026) — Region 99 (Loom-Chasms) & Siphon Pits

`python tools/scale-model/edit_424.py` rebuilds both southeastern biome polygons from a blank slate inside their
respective rims while preserving exact C1 continuity along each polygon boundary (`max_boundary_delta_m = 0.0 m`):

### Part I — Region 99 (`rmvraoas90co7`): The Loom-Chasms & Weavers' Cradle

Replaces the old 4.23 symmetric ring-crater and 778-cell circular lake (24,334 height cells / ~389,000 km²) with the
asymmetric tectonic rift province of **The Loom-Chasms & Weavers' Cradle**:

1. **Harmonic Rim Continuity & Scalloped Amphitheater Walls**: Solves the Dirichlet Laplace surface inside Region 99 from
   the exterior boundary heights (`+7,168 m` to `+13,462 m`) and domain-warps the inward distance field so mountain spurs
   and glacial valleys continue organically into the basin with zero polygonal cliff artifacts.
2. **Western Arable Piedmont (*Weavers' Cradle*)**: A curved crescent alluvial loess apron (`+2,050` to `+2,920 m`,
   `1.10–1.23 atm`) along the western/northwestern inner wall, watered by orographic spillover and snowmelt (`440–620 mm/yr`,
   class `Dfb`, 12,351 map px).
3. **The Fluted Monocline (*The Weave-Step*)**: Three stepped structural basalt terraces descending from `+2,060 m` to
   `+1,520 m` across cold semiarid steppe (`BSk`, 11,276 map px), notched by box-canyon chutes.
4. **The Loom-Chasms Tectonic Lattice**: A flat-topped horst plateau (*Shuttle Mesas*, `+1,380` to `+1,760 m`, `BWk`/`BSk`)
   dissected by 10 braided NNE–SSW extensional rift chasms (*The Warp Chasms*) and 7 acute-angle (`31°–36°`) conjugate
   splay canyons (*The Weft Canyons*) dropping `1,000–1,250 m` to chasm floors at `+250` to `+480 m` (`1.51–1.56 atm`,
   weathered over 4,235 cells with `smodel.terrain.weather`, mean cut 49 m, p99 182 m, max 527 m). Lapse-warmed chasm
   trenches form `BWk` (25,296 map px) and `BSh` (4,762 map px) microclimates.
5. **Mount Caelum Resurgent Massif**: Rises at `px [1350, 836]` from the central chasm nexus to `+4,596.7 m` (`Dsc`/`ET`/`EF`
   alpine cap), incised with radial barrancas and topped by a fumarole vent in `DATA.vents`.
6. **Terminal Rift Sink (*Lake Nim & The White Loom*)**: Drains the old 4.23 ring lake and establishes **Lake Nim** at
   `px [1418, 848]` (`level +240.0 m`, bed min `+217.7 m`, 33 height cells / `528 km²`, class `WS`) ringed by the halite
   playa flats of **The White Loom** (`zone = 5` salt basin).

### Part II — Siphon Pits (`rmvra9zogfm9t`): The Siphon Pits & Ostrukh Terraces

Replaces the old 4.23 flat 1,700 m marsh basin and 181-cell central lake (11,033 height cells / ~176,528 km²) with the
two-tiered volcano-tectonic province of **The Siphon Pits & Ostrukh Terraces** (`siphon-pits-plan.md`):

1. **NW Arable Half-Graben (*The Ostrukh Terraces*, Station 1)**: A down-dropped tectonic half-graben (`X_px 1184–1305`,
   `Y_px 1057–1180`) stepping down from the Stalker Range rim into 4 fertile loess agricultural terraces at `+1,855` to
   `+2,460 m` (`1.26–1.36 atm`, `Dfb` warm-summer continental highland, 7,373 map px, `420–560 mm/yr` rain + foehn
   warming), pooling into **Lake Ostrukh** at `px [1252, 1134]` (`level +1,850.0 m`, bed min `+1,833.8 m`, 14 height
   cells / `224 km²`).
2. **Central Dividing Fault Escarpment & *The Scarp Pass* (Station 2)**: A 2,100 m stepped columnar-basalt fault wall
   (`Dsc`, 1,809 map px; `BSk` toe/pass, 202 map px) separating the NW half-graben from the high SE plateau, notched at
   `px [1288, 1128]` by the S-curved structural gorge of **The Scarp Pass** and dissected by `smodel.terrain.weather`
   (mean cut 30–39 m, p99 188–201 m over 1,307 cells).
3. **SE High Basalt Plateau & Coalescing Maar-Diatreme Siphon Pit Swarm (Stations 3 & 4)**: A freezing flood-basalt
   shield plateau raised to `+4,280` to `+4,740 m` (`ET` alpine tundra, 25,604 map px; `EF` ice rim, 4,749 map px;
   `145–215 mm/yr`) perforated by **36 multi-scale coalescing phreatomagmatic maar-calderas and collapse pits** organized
   into 5 volcanic clusters. Where adjacent compound maars intersect, their shared ring-fault septa form razor-sharp
   basalt ridges (**The Arête Way**, Station 4, `+4,450–4,680 m`), while their sheer columnar-basalt walls plunge
   `1,800–2,200 m` to sunken geothermal pit floors at `+2,210` to `+2,495 m` (Station 3, `Cfb` 3,030 map px & `Cfa` 573
   map px thermal-inversion oases with `+7.5 °C` geothermal boost, `540–680 mm/yr` steam-condensation rainfall, 40 height
   cells / `640 km²` of boiling turquoise crater lakes, and 4 flagship diatreme vents in `DATA.vents`). All 63 river
   courses across both regions updated (`0` climbing courses).

### Part III (4.24b) — The 5-Region Southeastern Complex (`High Rift`, `Stalker Gate`, & `Mid Basin`)

Completes the southeastern mountain-and-basin complex by sculpting three contiguous regions that link `Region 99` and
`Siphon Pits` to `The Rift`:

1. **`High Rift` (`rmvhighrift100`)**: A southern highland-to-trough transition graben (`135,048 km²`) stepping down from
   the `+8,500 m` outer crater wall into terraced rift benches (`+1,400–2,800 m`, `Cfb`/`Dfb`/`BSk`) and a deep eastern
   rift arm.
2. **`Stalker Gate` (`rmvstalkergate`)**: A trans-divide structural pass network (`76,412 km²`) cutting through the
   glaciated Stalker Range (`+5,200–9,400 m`), featuring *Lake Vapora* (`+2,340 m`) and progressive WNW outer-wall slopes
   connecting `Weavers' Cradle` (`Region 99`) and `Ostrukh Terraces` (`Siphon Pits`) to the central basins.
3. **`Mid Basin` (`rmvmidbasin101`; the Slabfields since 5.1 edit 3)**: An enclosed intermontane piedmont basin (`79,164 km²`) with coalescing alluvial fans
   and step-faulted benches bridging `Stalker Gate`, `High Rift`, and `Siphon Pits`.

## 5.0 & 5.1: `build_425_master.py` (Nov 2026) — Unified 2 km/cell Grid, N/W Canvas Expansion (`1821 × 1723`), & Planetary Remodeling

`python3 tools/scale-model/build_425_master.py` unifies the scale model on a single **full-resolution `1821 × 1723`
(`2 km/cell`, `su = sv = 1.0`)** height and raster grid, expanding the canvas northwest by **`DX = +272, DY = +330` px**
(`544 km` west, `660 km` north; `smodel.page.LEGACY_SHIFT = (272, 330)` and `smodel.page.legacy_px(px, py)`):

1. **North & West Canvas Expansion (`smodel/nw_expansion.py`)**:
   - **Ria River Valley (`rmvriavalley`) & Spider Lake (`rmvyj4v2ozgb1`)**: A `1,300 km` sinuous alluvial trunk valley
     (*Pak-Ria* / `id: 9101`) fed by the `+1,460.0 m` highland lake (`WH`, parked biome kit `biomes/spiderlake/`) and
     bordered on the north by the dissected cherty dolomite and purple-red porphyry bluffs of **Neo-Ozarks**
     (`rmvyiyw8ucd1y`, drained by *Pak-Ma* / `id: 9107`).
   - **Outland Gate (`rmvoutlandpass`, `biomes/outlandgate/`)**: A `1,500 m`-deep right-lateral transtensional fault and
     jökulhlaup water-gap piercing the northeastern megacrater rim from North Outland Lake (`+1,734 m`) and Upper Gate
     Tarn (`+1,720 m`) down to `+1,460 m` via the *Outland Gate River* (`id: 9106`).
   - **NE Outer Wall (`rmvymakpc0pft`, `biomes/neouterwall/`)**: *The Glass-Skarn Bastion* — impact-crater terrace blocks
     and black pseudotachylite fault mirrors overprinted by Northern Korona epidote-garnet skarns and Arachnoid radial
     basalt dike-walls enclosing 3 geothermally heated `Cfb`/`Dfb` Boxwork Dike-Cauldrons (`+2,670`, `+2,810`, `+2,950 m`
     tarns).
   - **The Great Double Delta (`rmvdoubledelta`) & Web-Cleaver Gorge (`id: 9102`)**: Coalescing `0.0 m` estuarine
     distributaries where the Ria Trunk River and the Northern Korona / Arachnoid *Web-Cleaver Gorge* meet the NW Ocean.
   - **The Arch (`rmvthearch`) & Steaming Seamounts (`rmvseamounts`)**: Exposed subaerial mid-ocean spreading ridge with
     paired rift-shoulder horsts (`+500–2,050 m`), central axial graben (`< 250 m`), and 8 shallow phreatomagmatic vents.
   - **The Crook (`rmvthecrook`), Silent Vales (`rmvyk0ubpkdoy`), Sasquatch Tribes (`rmvyj1kvhx4m4`), & Copper Glacier
     (`rmvcopperglacier`)**: Western structural peninsula, sheltered cool-temperate cedar-fern vales (`+1,380–1,680 m`
     lakes draining via `id: 9110`), high periglacial hanging troughs (`+5,880–6,240 m`), and banded malachite-azurite
     glaciers feeding Copper Tarn (`+2,380.0 m`).
2. **Farside Tsunami Coast (`rmvyk62bgdvs3`) & Farport (`s998483c9b`)**:
   - **Tsunami Physics (`DATA.tsunami_farside`)**: Design tsunami wave crest **`50 m`** (`35–55 m` range along exposed
     headlands), wave-planed salt-bleached bedrock scour bench to **`65 m`**, V-shaped megaboulder chevron ridges to
     **`38 m`**, and maximum catastrophic run-up ceiling **`100 m`**.
   - **Farport & Līng-Mā Estuary (`r002`)**: **Farport** (`s998483c9b`) stands on the near-shore coastal bluff plateau at
     **`px (294, 588)` at `212.0 m`** (dry land, safely above the `100 m` run-up ceiling), overlooking the **`0.0 m`
     sea-level drowned estuary harbour at `px (290, 588)`** where the last reach of *Līng-Mā* (`r002`) grades smoothly to
     `0.0 m` sea level (`mouth_m = 0.0`).
3. **Volcanoes, Lava Tubes, & Remodeled Interior Biomes (`smodel/volcanoes.py`, `east_abyss.py`, `tier1_biomes.py`,
   `tranche2_biomes.py`, `tranche3_biomes.py`, `biome_transitions.py`)**:
   - **Volcanic Edifices**: Preserves and sharpens **Throne** (`px 847, 834`, rim `7,220 m`, floor `6,340 m`),
     **Lesser Throne** (`px 1130, 854`, WNW rim `6,880 m`, crater floor `6,070 m`), **Godthrone** (`px 968, 1012`, peak
     `25,000 m`, floor `21,194 m`), **Godstep Head Vent** (`px 892.8, 1145.2`, peak `2,850 m`, floor `2,700 m`), and the
     **Catch–Xanadu Twin Stratovolcanoes & Parasitic Cones** (`px 988, 1458` at `12,480 m`, `px 1042, 1498` at `11,920 m`,
     `px 1007, 1472` at `9,493.1 m`, and `px 1024, 1485` at `7,535.4 m`). Adds **`DATA.tubes`** (15 subterranean lava tube
     systems) and 3 Zeijani cavern settlements.
   - **Impact-Crater Wall Consistency**: Aligns `n highlands`, `s highlands`, `e inner wall`, `w outer wall`, `NW outer wall`,
     and `ne outer wall` with concentric listric megaslump terraces, pseudotachylite fault mirrors, and radial impact-tear
     dykes/chutes.
   - **Cultural River Naming (`smodel/river_names.py`, `smodel/frozen_river_names.json`, `river-names-5.1.md`)**: Names all 885 rivers and wadis across 27
     cultural tongues and records both the `4.21/4.23 Old Name` (`r['old_name']`) and `5.1 New Name` (`r['name']`). River naming is locked in fixed ID order, seeded deterministically on `(river id, tongue)` via SHA-256, and backed by `smodel/frozen_river_names.json` (`r002 = Līng-Mā`) so rerouting or reordering rivers never changes any river's name.
   - **Xanadui names regenerated to the tongues sheet (the owner, 2026-11-03)**: the 30 generated `xanadui` courses
     (Xanadu Sultanate, Vale of Xanadu, xanadu, Oidong Valley) had an Arabic-flavoured `Rīfar al-…` / `Gūlī al-…` style the
     owner ruled wrong. They now follow `lore/tongues-of-krator.html` and the 4.21-4.23 layer: adjective first, *Riwā*
     river, *Siṭrīm* stream, *Ḍrāi* dry valley (*Reḍ Ḍrāi*, *Solṭ Siṭrīm*, *Keb Riwā*). The fixed *Ālph* (`r070`) is kept;
     no other river's name changed. Only those 30 entries of `frozen_river_names.json` and `rivers.json` were rewritten.
4. **Old-Area (`X >= 272, Y >= 330`) Boundary Seam, Station, & River-Bank Notes (5.1 Round 2 & Round 3)**:
   - **Farside's north (`around px 353, 451`, up to `1,247 m` in `203d69d58`) & Farside's `strand` station (`px 302, 570`, `1,718 m` in `203d69d58`)**:
     In `203d69d58`, clearing `old_lake_guard` across the entire `px < 545, py < 625` box and widening `w_coast_new` to `24 px` caused coastal seam smoothing to bleed `20–80 px` inland into old Farside, accidentally lowering northern Farside slopes and dropping Farside's `strand` station (`px 302, 570`) from `2,162.4 m` to `1,717.9 m`. That move was **not intended** and has been **restored** by restricting `old_lake_guard` relaxation strictly to `0.0 m` coastal ocean cells within `12–16 px` of the `X = 272` and `Y = 330` expansion seams (`strand` at `px 302, 570` is back at `2,162.4 m`, within `145.6 m` of its `2,308 m` station datum).
   - **Farside's coast (`around px 278, 608`, up to `1,644 m` at `px 273, 602`)**:
     Intended along the immediate `X = 272` western expansion seam (`px 272..288, py 580..608`) and at the *Līng-Mā* (`r002`) sea-level estuary (`px 278..290, py 586..589` at `0.0 m`) and Farport bluff (`px 294, 588` at `212.0 m`), where retired coastal ocean cells and the `3,346 m` seam step at `(273, 602)` were graded so the Farside–Crook shoreline crosses `X = 272` without a `1-px` vertical cliff.
   - **NW outer wall (`around px 495, 350`, up to `1,797 m` at `px 503, 330`)**:
     Intended right along the `Y = 330` northern expansion seam (`py 330..342`, including `503, 330`), where relaxing `old_lake_guard` on retired `0.0 m` ocean cells and applying `w_n_seam_smooth` removed the `1-px` vertical cliff across `Y = 330`. Further south inside the old area (`py >= 344`, including `495, 350` and `nwouterwall`'s `yeti` station at `px 414, 506`), the move in `203d69d58` was accidental spillover from `w_nwow_north` and `old_lake_guard` and has been **restored** (`yeti` station at `414, 506` restored to `5,647.0 m` on Cold Lake).
   - **NE outer wall (`rmvymakpc0pft`)**:
     Expected moves from sculpting *The Glass-Skarn Bastion* (concentric listric slump benches, Arachnoid boxwork dike-walls, and 3 hydrothermal dike-cauldrons at `+2,670–2,950 m`).
   - **Stalker Gate (`around px 1383, 1163`, max cell `px 1391, 1170`: `1,909.9 m -> 3,784.8 m`, `+1,874.9 m` in Round 2)**:
     Caused by Round 2 Item 5's `hit_uphill` river-meander guard (`build_425_master.py` line 779). In Round 1 (`203d69d58`), the legacy river sinuosity pass pushed `r_sg_vapora_bigga` (*Vapora Riba*) laterally onto the `3,785 m` Stalker Gate canyon wall and then carved the river channel + monotonic descent down to `1,910 m`, gouging an artificial `1,875 m` notch into the cliff wall and creating an uphill climb along the course. In Round 2 (`3e35e605f`), `hit_uphill = En_exp[ny_i, nx_i] > (En_exp[iy_p, ix_p] + 4.0)` kept `r_sg_vapora_bigga` on its `1,910 m` canyon floor, restoring the `3,784.8 m` canyon wall at `(1391, 1170)`.
   - **Region 99 (`around px 1676, 1153`, max cell `px 1670, 1144`: `276.2 m -> 1,614.5 m`, `+1,338.3 m` in Round 2)**:
     Caused by the same `hit_uphill` river-meander guard in Round 2 Item 5. In `203d69d58`, the sinuosity pass pushed `r459` (*Aina Guli*) laterally out of its `276 m` Loom-Chasms chasm floor onto the `1,615 m` monocline scarp wall and carved the wall down to `276.2 m`; `hit_uphill` kept `r459` in its chasm bed and restored the `1,614.5 m` scarp wall at `(1670, 1144)`.
   - **w rift highland (`around px 378, 1277`, max cell `px 372, 1284`: `2,338.5 m -> 3,586.5 m`, `+1,248.0 m` in Round 2)**:
     Caused by the same `hit_uphill` river-meander guard in Round 2 Item 5. In `203d69d58`, the sinuosity pass pushed `r009` / `r298` laterally from the `2,339 m` Rift valley floor onto the `3,587 m` `w rift highland` canyon wall and carved the wall down to `2,338.5 m`; `hit_uphill` kept the river on the valley floor and restored the `3,586.5 m` canyon wall at `(372, 1284)`.
5. **Ancient's Valley Blast Basins & Southern Inner Wall Scarp (5.1 Round 3)**:
   - **Seven Vitrified Blast Basins & `17.4 m` Lake in `ancient's valley` (`rmva8s97fa99i`)**:
     The Ancient's Valley / SW Lowlands terminal lake (`Body 242`) is settled to **`17.4 m`** (`lake_level_m = 17` on `"western lake (Ancient's Valley) outlet"` in `DATA.outlets`), grading its old `-431..-700 m` trench bed to a shallow `-12..-28 m` lake bed and clamping stale `wlev > 18 m` shore cells to `17.4 m`. The seven vitrified ordnance blast basins are cut **last in the terrain pipeline** so every basin reads as a flat-bottomed depression (`85–110 m` below its local pad) ringed by a raised `+36..+48 m` vitrified glass rim: 4 dry basins at `(476, 915)` (`r = 6 km`), `(398, 966)` (`r = 5.5 km`), `(450, 896)` (`r = 5 km`), and `(406, 908)` (`r = 6.5 km`); 2 drowned lake basins at `(428, 948)` (`r = 7.5 km`, floor `-44 m` under `17.4 m` water) and `(460, 962)` (`r = 7 km`, floor `-46 m` under `17.4 m` water); and 1 half-drowned shore basin at `(420, 984)` (`r = 6.5 km`, north half drowned at `17.4 m`, south half dry melt-sheet).
   - **Southern Inner Wall Scarp (`biomes/clivobredos/PLAN.md` §5 & §14.1, `px 745–930, py 1022–1060`)**:
     Sculpted along the `s highlands` north edge over `hyperjungle S` and `savage hyperjungle` as a sharp `4–5 cell` (`8–10 km`) step from the `210–420 m` talus foot through the `1,520–1,950 m` cloud-forest bench (`Cfb`) to the `3,320–3,780 m` paramo rim crest (`ET`), indented by 15 recessed V-ravines and projecting megabreccia buttresses while keeping **Spirladunon** (`px 800, 1017` at `1,398.2 m`), **Voth** (`px 742, 1018`), **Torus** (`px 774, 1007`), and **Pylon** (`px 869, 1002`) intact.

## 5.1 edit 1: `history/edit_511.py` (2026-11-09): the owner's decisions on the biome plans

`python3 tools/scale-model/history/edit_511.py` edits `model/data` (and the records below) in place and writes
`history/edit_511.report.json`; it refuses to run twice (the cave record is its marker). Every number is the plans'.

- **The Epidote-Steam Tarn's way in** (`biomes/neouterwall/PLAN.md` 2a). The **Portal Valley**: a trough one to two cells
  wide cut into the NE outer wall's back from 1330,295 to 1331,302, floor 5,530 / 5,750 / 5,850 / 5,900 m at rows 295 /
  298 / 300 / 302, cut 0 to 1,314 m, 28 cells, draining north (no pit made). The **Epidote Cave** (`tube_epidote_16`): a
  hypogene marble cave on the Outland Gate fault, portal 1331,302 by 1333,312, 1335,322, 1337,330 to the inner mouth
  1340,336 (~2,700 m), 71 km, with the Portal, the Marble Hall and the Inner Mouth as caverns. A record only: nothing is
  carved; its floors are in its `notes` (its `depth_m` is 0, as it cannot describe a passage 6 km down).
- **The Godthrone's brine lake** (`biomes/godshearth/PLAN.md` 1a), relocated from the caldera (where 5.0 cleared it) to
  **876,1440**: 29 cells (116 km²) at 6,420 m, bed 6,270-6,380 m (a carve of up to 560 m on the east), behind a lip
  held at 6,750-6,800 m (a fill of up to 983 m on the west, where the ground fell to 5.8 km), spill 6,768 m: closed,
  22 km above r442's head (the bloodfalls; r442 unchanged). The stale basin record at 842.7,1397.5 moved to it (`salt
  lake`); `cav_god_brine_throat`'s note (6,415 m under the ice) rewritten as the drained lake's throat.
- **Godshearth's climate** (the same plan, section 3). `build_425_master.py` (l. 4164) forced a Cfb oasis in as
  `old = native (1 - w) + target w`, `w` reaching 24 px past the polygon onto the walls; the edit swaps the old target for
  the new one under the same weight (rebuilt without the 5.0 build's noise terms), so the walls keep their seam with the
  flank: warm month 15 C and cold month -2 C at 3,640 m, 6 C per km (signed: the spillway is warmer), mean their middle;
  hottest afternoon 9 C over the warm month (24 C), coldest night 8 C under the cold month (-10 C), to -18 C in the cold-air
  pools (the bowl's lowest floor, under 3,650 m, away from the hot lake: 46 cells). Floor +7 C (15/-2, 24/-10), benches
  +4 C (12/-5, 21/-13), spillway +9 C, 5 km -1 C. Classes from the temperatures (rain 750-925 mm, never B, always `w`):
  Cwb on the floor (Dwb on its upper edge: the cold month crosses -3 C at about 3,720 m), Dwb on the benches, Dwc and ET above, where the old block set them (w > 0.2, under 6,250 m). The
  rain totals are kept; their season (about 70% in summer afternoons) is in the region's note, as the model holds annual
  rain only. The Godthrone's native field round the caldera is warm for its height (+5 to +22 C at 7-8 km): untouched.
- **The Gate** (`sthegate`) moved from 1408,414 (8,002 m) to the Outland Gate's Narrows, **1438,326** (1,423 m), its note
  the toll fort and the long wall (`biomes/outlandgate/PLAN.md` 5).
- **Region 99** (`rmvraoas90co7`): its north edge rerouted along the Great Chasm's south edge (1736,1013 by 1723,1032,
  1696,1028, 1667,1022, 1660,1003 to 1662,998), so the sill and the trade post (1697,1028) are the Great Chasm's; the
  overlap falls from 1,544 cells to 57 shared edge cells.
- **Where the records live.** The page's defaults (`model/src/60-settlements.js`, `51-region-store.js`, with one-time
  reconciles `krator.settMoved.5.1e1` and `krator.regMerged.5.1e1` for browsers holding a saved copy) and
  `openworld/little-demo/source/regions.json` are edited by the script. **The live artifact's database is on the old
  canvas:** 110 of its 112 settlements and 93 of its 99 regions are the 4.2x coordinates, exactly (-272, -330) from the
  defaults, and the page draws them unshifted over the 5.1 defaults. The edit wrote only its two records there, on the 5.1
  canvas and marked `canvas: "5.1 (1821x1723)"` (`sthegate` v2, `rmvraoas90co7` v2); the rest wants a migration.
- `tests/test_smodel.py` section 14 checks the valley's floor and trough, the cave record, the lake (29 wet cells at
  6,420 m, a lip over 6.7 km, r442's head, the basin record), the cavern note, the climate (floor, lapse, Cwb), The Gate
  and the sill.

## 5.1 edit 2: `edit_512.py` (2026-11-09): Godshearth's vent records

`python3 tools/scale-model/edit_512.py` adds six records to `model/data/vents.json` and writes `edit_512.report.json`; it refuses
to run twice. The owner (2026-11-09): "vent records can go on the model" (`biomes/godshearth/PLAN.md` section 8, model
amendment 1). Each is `region` Godshearth, its `floor` the model's ground under it (read from the heights): the hot lake's
bed vents and shore vents (`spring`), the shore geyser field (`geyser`), the shore vent line and the grove's vent line
(`fumarole`, with `line`: its points in 5.1 px; `px` is their middle) and the spillway's head (`fumarole`). New fields on these
records only: `name`, `T` (the ground's temperature at the vent, C) and `reach_m` (where its heat falls to the soil's: KTHERM's
reach). `model/src/30-vents.js` draws `fumarole` and `spring` as steam, as `geyser`. No raster moves. Godshearth's build reads
the records (`biomes/godshearth/build.py`, `GH_MODEL_VENTS`). `tests/test_smodel.py` section 15 checks them. The published
artifact is not republished by the script.

## 5.1 edit 3: `edit_513.py` (2026-11-09): the owner's decisions on the Firebliss Range

`python3 tools/scale-model/edit_513.py` edits `model/data`, the page's default regions and `river-names-5.1.md` in place and
writes `edit_513.report.json`; it refuses to run twice (Copper Glacier's trimmed edge is its marker). `biomes/firebliss/PLAN.md`
section 9 is the plan's side.

- **Copper Glacier** (`rmvcopperglacier`) trimmed to the Firebliss Range's north edge: it overlapped 15,868 cells (57% of
  the range: Mount Pyre, Cinder-Crown, Firebliss Mons, West Bliss Cauldron, the Great Vale). The two share their edge's 113
  cells; the airless strip west of Firebliss's west edge (806 cells, x 48-73) is left to neither. Firebliss's empty note is
  written and Copper Glacier's says it was trimmed. A one-time reconcile (`krator.regMerged.5.1e3`) gives a browser holding a
  saved copy the two new defaults. **The live artifact's database is not written**: its regions are still on the 4.23 canvas
  (5.1 edit 1's note), so these two records wait for that migration.
- **The Firebliss rivers** (Yan, Tlahn and Weyt Warra) were notched into the ground at their vertices only (step 9E carved
  them, and the Labyrinth's pass rebuilt its mesas over them): between the vertices the ground rose 390-590 m, so the four
  valley lakes had no outlet. Each is rerouted by the least-cut route from its lake (a step costs its length times 1 + its
  cut over the lake's level per 100 m; the Tlahn through Solfatara Glen) to step 9E's own target, and carved: the bed at the
  lake's level at the outlet, linear in length to the next lake (or the target's ground), never above the ground, never
  rising; one cell wide, walls at 25 degrees, the ground beside lowered by no more than the course was. Cuts on the courses:
  median 130-250 m, at most 470-655 m (a pass), 1,491 cells; every dry cell falls; no lake lowered (a rim cell taken under its
  level is held at it). Lengths 169 / 341 / 218 km on the grid's steps (were 160 / 326 / 214); the records keep every cell of the course, since a line between cells further apart crosses ground the carve left. The old strokes are painted out of `st` and `t`
  (`paint.inpaint`) and the new ones painted in with step 9E's strokes. The records carry the course, `bed_m`, `region` and
  `to` (Yan Warra joins Fell-Block Beck; the others end in the Labyrinth's Lakes 3 and 6, which have no outlet).
  **Left for the Labyrinth:** its four rivers have the same fault (they climb 320-535 m); 128 of the map's 893 courses climb
  over 150 m somewhere (a map-wide pass).
- **`th` and `tl`** (hottest afternoon, coldest night) set by 5.0's rule (`climate.extend_latitude_temps_and_wind`): `th = tw
  + d`, `tl = tc - d`, `d = clip(6.2 (1 - .42 m) + 2.2, 2.2, 11)`, `m = exp(-px to water / 38)` (6.5-8.4 C here). Where they
  were 0-coded on land (215,770 cells: the 5.0/5.1 blocks set `tm`, `tw`, `tc` only), in the Firebliss-Labyrinth block (20,606,
  stale under the block's new months), and where they contradicted their own months (431,710: a hottest afternoon under the
  warm month or a coldest night over the cold one, mostly the 5.0 expansion strips the later passes warmed). The 1,531,739
  land cells whose `th` and `tl` agreed with their months keep them (7,121 of them have nights over 20 C under the cold month).
- **The five Firebliss vent records** given `floor` (the crater's), `radius` (its rim, km) and `scale` .4: the page drew them
  at NaN, and the resource bake's volcanic field reached 22 km round each (now 39-45 km, about each cone's base).
- Temperatures lapsed with the carve; rain, class and zone re-derived where it moved (`climate.reclimate`: 2,648 cells, 1,410
  changed class); the paints relit and retinted.
- `river-names-5.1.md`: every row's length, source -> mouth and "Drains To" from the records (777 rows). The generator read
  "Drains To" from `to.name` or `to.kind` only, so every river that ends in a lake or a basin said "sea";
  `river_names.drains_to` now reads every form of `to`.
- After it: the resource rebake (`geology.py`, the command in `kits/resources/GEOLOGY.md`), `test-res.js --ledger`, the Godot
  field test, and the Resources and Copper Glacier pages rebuilt. `tests/test_smodel.py` reads `archive/little-demo/source`
  (the open world's little demo moved there).

## 5.1 edit 4: `edit_514.py` (2026-11-10): Ostrukh Riba into Lake Ostrukh; Godstep's dry playa

`python3 tools/scale-model/edit_514.py` edits `model/data` in place and writes `edit_514.report.json`; it refuses to run
twice (the river's `rerouted` field is its marker).

- **Ostrukh Riba** (`r_mb_siphon_breach`; the owner, 2026-11-10: "course may be wrong", then "Yes, reroute it"; Mid Basin's
  springs read as one aquifer shared with Lake Ostrukh). Its gloss said it feeds Lake Ostrukh, but it ran 300 km north out
  of the flagship maar (40 cells at 2,040 m round 1584,1348) into Region 99. Now:
  - a **travertine sill** across the north breach: the 39 cells within 2 of the pool and north of its south shore that stood
    under 2,050 m (2,018-2,030 m) are held at 2,050 m (raised up to 32 m); the gorge below stays, dry;
  - a **south outlet** at 1584,1351 with its sill at 2,036 m (the pool keeps its 2,040 m), and a channel routed
    (`smodel.rivers.route_river`, never back north of the pool) 109 cells, **262 km**, to **Lake Ostrukh** (1,850 m) at
    1528,1459, its bed falling at least 0.5 m a cell and at least 30 m under the land: cut 64 m on average, 148 m at most
    (at 1582,1356, through the maar's south rim); banks eased as `carve_river` does. A flood from the pool now finds the
    outlet at 2,036 m toward the lake and the sill at 2,050 m toward the gorge;
  - its **flow is the model's**: Turc runoff (`evap_k` 1.24) down the carved ground's D8 drainage, 0.9 m³/s from 15,400 km²
    of steppe, not Gemini's 340 m³/s; `perennial` (spring-fed), width 4 m. A springs term sized to close Lake Ostrukh's
    books came out at zero: the land's runoff already brings the lake 13.4 m³/s against 9.2 m³/s of evaporation less
    3.1 m³/s of rain on it, so the model says the closed lake gains water (an outlet the model does not draw, or rain to
    scale down: `hydro.json`'s sealed books).
- **Godstep's dry playa** (`biomes/godstep/PLAN.md` section 1, note 3; the owner, 2026-11-03): the 437 cells (1,748 km²) of
  `godstep valley` (`rmvkbfspgsmr3`) classed WH with no water under them take the class of the dry land most like them
  (the 12 nearest in place, height and mean temperature): BSk 383, Csb 35, Csa 11, Dsb 8. The climate map is repainted;
  nothing else moves.
- **The regions' source.** `openworld/little-demo/` was retired to `archive/` (5be246474), so `tests/test_smodel.py` read
  no regions (and silently skipped the river-name check). `smodel.page.regions()` and `settlements()` now read the page's
  own defaults (`model/src/51-region-store.js`, `60-settlements.js`), which hold the same 128 regions; the tests and this
  edit use them. `build_425_master.py` (frozen) and the history above still name the old path.
- `tests/test_smodel.py` section 16 checks the course, the pool, the sill and the playa.

## 5.1 edit 5: `edit_515.py` (2026-11-11): Godshearth's vents and outlet, the Loom Chasms, the Catch's oases, High Rift's gorge, e highlands, the Stalker Peaks

`python3 tools/scale-model/edit_515.py` edits `model/data` and the page's defaults (`model/src/51-region-store.js`,
`60-settlements.js`, with one-time reconciles `krator.regMerged.5.1e5` and `SETT_ADDED['5.1e5']`; `5.1e2` is Pinnacle Rock's, `5.1e3` the Firebliss
Range's) and writes `edit_515.report.json`; it refuses to run twice (the outlet river is its marker).
The owner, 2026-11-11: "yes go godhearth vents etc; Region99 > neighbors (also can we fix its name as loom chasms once and
for all), catch oases, high rift gorge", and "go 1 and 4" on the record list above.

- **Godshearth** (`biomes/godshearth/PLAN.md` section 8, amendments 1-2):
  - the caldera's **vents** are 5.1 edit 2's six records (the hot lake's bed and shore, the shore field and line, the
    grove's line, the spillway's head): this edit, first run before that one landed, wrote three geyser records at the
    same three sites, and on the merged model adds none (reconciled 2026-11-11; every other number below is the same in
    both runs);
  - an **outlet river**, `r_gh_spillway`, named by the model's namer **Āirã Siṭrīm** (Xanadui): the hot lake (3,642 m) stood
    over its own shore (3,605 m at 838,1397), so a **sinter rim** holds it (7 shore cells to 3,644 m, up to 23 m) and its one
    way out is a sill at **3,640 m** (837,1396); the channel runs 59 cells, **124 km**, down the spillway and off the shield
    to r442 (Solṭ Siṭrīm, the old Rīfar al-Bihār: below) at 846.7,1453.6, its bed 3,640 to 2,549 m (cut up to 100 m);
  - its flow is the model's Turc runoff down the carved drainage, every other course a sink: **183.7 m³/s** from about
    74,000 km² with air. The number is the same in any box from 280 by 380 px to 530 by 650 px: the caldera, a hole in the
    Godthrone's south flank, takes the drainage of the flank above it. r442 below the junction now carries 197.0 m³/s and
    r272 (to the Rift's lake at -717 m) 198.1 m³/s. **Kept at 183.7 m³/s, perennial with a summer peak (the owner,
    2026-11-11: "keep 184"); the rain field is left as it is.** The breakdown, per cell from the model's own rain (`p`)
    and mean temperature (`tm`), Turc runoff with `evap_k` 1.24 (this basin is not one the hydro books scale; rain scale
    1.0), the hot lake held by its rim:

    | Part of the catchment | Area | Rain | Runoff | Flow |
    |---|---|---|---|---|
    | the whole catchment (D8, every other course a sink) | 74,644 km² (74,232 with air) | 193 mm | 78 mm | 183.7 m³/s |
    | the caldera alone (the `godshearth` polygon) | 8,740 km² | 840 mm (the owner's 750-925 kept) | 379 mm | 104.0 m³/s |
    | the flank outside it, 4-6 km | 8,912 km² | 508 mm | | 71 m³/s of its 79.7 |
    | the flank above 6 km: dry | 55,060 km² | 5-42 mm | | 8.4 m³/s |
    | the hot lake (72 km²) | | | | -2.3 m³/s evaporation, +0.1 rain: it spills |

    **On record (2026-11-11): the flank's wet 4-6 km band is the 5.0 build's forced Godshearth rain** (`build_425_master.py`
    l. 4173, `rain = native (1 - w) + target w`, the same 24 px weight as the temperatures), not the Godthrone's own: the
    flank beyond that ring at 4-6 km has 10 mm, the Godthrone elsewhere at 4-5 and 5-6 km 273 and 179 mm (ET, EF), and the
    band's rain recovered from the blend is ~280 mm. With that rain the flank gives ~27 m³/s and the river ~129 m³/s (~106
    if the flank is as dry as past the ring). **Superseded by 5.1 edit 6** (the owner, 2026-11-11, after hearing this:
    "make it 129", replacing "keep 184"): the walls are unforced and the river carries **130.7 m³/s** (below).
- **The Loom Chasms** (`rmvraoas90co7`, the id kept: the store and the plans key on it) is the region's name; it was
  **Region 99**. It wins its overlaps: **Stalker Gate** (`rmvstalkergate`) and the **stalker range** (`rmvkknh1am4fw`) lose
  the cells they shared with it (shapely's polygon difference, the largest piece kept): 3,509 and 1,137 cells before, 75
  and 36 shared edge cells after. Code that matches the old name keeps it beside the new (`geology.py` `BASALT_REGIONS`,
  `smodel/river_names.py`, `extract_region.py`); the live plans say the Loom Chasms.
- **e highlands** (`rmvkaq9fftvpp`) is the old `e inner wall`'s name (the record list's item 1; `ancient_roads.py` takes
  both; `extract_region.py` already did).
- **The Stalker Peaks** (`rmwstalkerpks`, geographic; item 4; `biomes/catch/PLAN.md` 6c): the hull of the Catch's eastern
  edge and the plan's four peaks and Hub 01 (4.21 px + 272,330: 1287,1293 at 14.9 km; 1321,1481, 14.0; 1397,1505, 14.9;
  1411,1409, 11.8; Hub 01 at 1344,1409, 4,351 m), less both Catch polygons: 11 points, 91,196 km², ground p10/50/90
  5.9 / 8.4 / 12.7 km, every peak and Hub 01 inside, 59 edge cells shared with The Catch.
- **The Catch's oases** (`biomes/catch/PLAN.md` section 8): four pins, outposts, Yuni names first and every form in the
  note: **Kolli** 1058,1367 (1,446 m), **Arfwai** 1090,1387 (1,074 m), [Stair 1106,1442, already a pin], **Bitta**
  1088,1455 (1,576 m), **Lasso** 1083,1474 (1,509 m). The plan's points were 4.22's; on 5.1 they land at 3.4-7.0 km, and
  the Catch's floor (under 1,600 m) is ~110 px long, so the five sit at fans' toes (floor cells at 1,000-1,600 m under a
  150 m rise) in the plan's order along it, two north of Stair and two south: closer than the plan's 100-150 km.
- **High Rift's gorge** (`biomes/highrift/PLAN.md` section 1): the plan's "34 km gorge from px 1395 to 1361" is 34 px, 71 km
  of Verdigris Beck's course (33 cells, 1394,1658 to 1362,1666). On 5.1 the stretch is a broad valley floor (2.6-2.9 km),
  not a slot, so it is cut as an **inner gorge** one cell wide, its bed at least 100 m under the floor (cut 70 m on
  average, 115 m at most; its walls 84 m over the bed at the median), falling from 2,783 m to a lip 15 m over the
  Caldron (2,580 m): the floor near the Caldron stands only ~40 m over it, so the gorge shallows to its mouth and the
  plan's cataract there is small. The beck's `bed_m` follows it.
- **Xanadui river names.** `frozen_river_names.json` held the owner's 2026-11-03 names for the 30 Xanadui courses
  (b6763589c), but `model/data/rivers.json` had been merged back to the old `Rīfar al-…` names; the edit carries the 30
  over (`edit_515.report.json`, `xanadui_names_restored`), and the 4 junctions that named one of them now say its new
  name. Nothing else's name moved (asserted).
- The live artifact's database gets the three regions, the new region and the four pins.
- `tests/test_smodel.py` section 17 checks each.

## 5.1 edit 6: `edit_516.py` (2026-11-11): the Godthrone's walls round Godshearth unforced; Āirã Siṭrīm at 130.7 m³/s

The owner, 2026-11-11: "make it 129" (after hearing that the flank's wet 4-6 km band was the 5.0 build's forced rain).
`python3 tools/scale-model/edit_516.py` edits `model/data`, writes `edit_516.report.json`, refuses to run twice (the
river's `walls_unforced` field is its marker).

- **The rain.** `build_425_master.py` (l. 4173) forced Godshearth's rain in as `native (1 - w) + target w`, w reaching
  24 px onto the walls. Inside the `godshearth` polygon the rain stays (the owner's 750-925 mm). Outside it the native rain
  is recovered from the blend where w leaves enough of it (0.02 < w < 0.85) and carried in from the nearest such cell where
  it does not: 5,451 cells changed; the walls' 4-6 km band (9,292 km²) from 541 to 300 mm, the walls as a whole from 324
  to 156 mm. Temperatures, heights and water do not move.
- **The walls' classes** (where the old block set them: w > 0.2, land, under 6,250 m, outside the polygon; 2,790 cells)
  are the model's own again: each takes the class of the unforced land with its climate within 300 px (the 40 nearest
  in rain, mean, warmest and coldest month and air, as `smodel.climate.reclimate` decides one), then the majority of each
  5x5 window (one cell's vote is speckled). 2,256 moved, from Dwb 1,186, Cwb 590, ET 215, Dwc 172, Cwa 93 to Csb 575,
  EF 572, ET 408, Dfb 352, Dsc 269, Dfc 33 and a few others: the dry-summer and cold classes the Godthrone's own flank
  carries. A fresh Köppen with a summer-rain dry test would have made 1,239 of
  them desert; the model's convention is kept instead.
- **Āirã Siṭrīm** (`r_gh_spillway`), recomputed as edit 3 computed it, from the new field: **130.7 m³/s** (the caldera
  104.1, the walls 27.1; it was 183.7), perennial, a summer peak. Every other course whose catchment held changed cells
  scales its own share by its catchment's runoff, new over old, and passes the change down its `to` chain: **r442** 197.0
  to **138.6** m³/s, **r272** 198.1 to **139.7** (to the Rift's lake at -717 m), **r836** (a wadi) 2.9 to **1.1** (runoff
  ratio 0.375), **r837** 1.6 to **0.1** (0.046).
- **What else it reaches:** regions over changed cells: godthrone (4,793), Xanadu Sultanate (663), xanadu (612), The Rift
  (422). No biome station's pin and no lake stands on the changed ground. The Godthrone kit's `-blood` station (r442's
  bloodfalls, not built) will read r442's lower flow.
- `tests/test_smodel.py` section 18: the walls' band under 400 mm, the caldera's rain kept, the river at 120-135 m³/s.
## 5.1 edit 7: `edit_517.py` (2026-11-12, run on main 2026-11-16): the Slabfields (was Mid Basin)

Written as 5.1 edit 3 (`edit_513.py`) on `claude/slabfields`; renumbered 7 at the merge into main, where edits 2-6 were taken,
and re-run on main's data (edits 4-6 in it): its own river check passed with Ostrukh Riba on its rerouted course. The
reconcile key is `krator.regMerged.5.1e7`. Below, the branch's text: read "edit 3" and `edit_513` as edit 7 and `edit_517`.

`python3 tools/scale-model/edit_513.py` edits `model/data` and `model/src/51-region-store.js` in place and writes
`edit_513.report.json` (`--dry-run` runs every step and check and writes nothing); it refuses to run twice (the springs list
is its marker). Every number is `biomes/slabfields/PLAN.md`'s (sections 3 and 5): the owner's decision of 2026-11-12 to
re-plan Mid Basin around Io-style tilted crustal blocks. (Edit 2, `edit_512.py`, the Firebliss patera and the pancake
domes, is another session's; the two touch no common cell, and whichever merges second reruns its own script on the merged
data.)

- **Four slabs, one split**, each a block of flood basalt thrust up on the squeezed side of the stress hinge (the plan's
  section 3.2: the middle bench, y 1355-1400) and tilted: a cliff one to two cells high on a lobate front, a straight ramp
  falling to the plain behind, its crest tapering over the last 5-6 km at each end and the slab narrowing there.

  | Slab | Centre | Size | Cliff faces | Plain / crest | Ramp |
  |---|---|---|---|---|---|
  | the Anvil | 1662,1376 | 40 x 18 km | N | 3,287 / 5,356 m | 7.0 degrees |
  | the Halves, NW and SE | 1715,1366; 1729,1382 | 14 x 10 km each, 42 km apart | N | 3,234 / 4,674; 3,435 / 4,875 m | 9.1 |
  | the Leaner | 1600,1397 | 30 x 12 km | NNW | 2,110 / 3,355 m | 6.7 |
  | the Backstop | 1690,1411 | 28 x 12 km | S (a back-thrust) | 4,367 / 5,370 m | 5.7 |

- **An apron** in front of every cliff: a lobe 60-140 m thick at the foot, running out about four cliff heights (Heim's ratio
  about 0.25), narrower than the cliff; 56-264 km2 each.
- **Two paterae with spring lakes**, closed: the Leaner's (1601.5,1388.6; 10 km across, floor 1,907 m, lake 16 cells at
  1,997 m, spill 2,073 m) and the Halves' (1722,1374, in the split slab's gap; 12 km, floor 3,062 m, lake 21 cells at
  3,102 m, spill 3,260 m). Each has a **basin record** (`kind: 'lake'`, with `name`, `region` and `source: 'spring'`).
- **`DATA.springs`** (new: `model/data/springs.json`): the region's eight springs, one record each (`id`, `name`, `px`,
  `ground_m`, `kind`, `water`, `region`, `source`, `notes`): the model's three maar springs and the Warp Head, and the
  edit's two patera springs, the Anvil's apron toe and the Leaner's ramp foot. The page does not draw them yet.
- **The climate** follows as edit 1's did: temperatures lapsed with the surface (437 cells), rain, class and zone
  recomputed by `smodel.climate.reclimate` (891 cells, 219 changed class: the crests ET, the ramps Dsc and Dfc), the lakes
  `WH`; `rt` and `ct` repainted, all four maps relit, `st` and `t` retinted, the lakes painted the flagship maar's lake.
- **Only the Slabfields' own cells move**: its polygon less the 2,879 cells it shares with the Stalker Gate, Region 99 and
  the Siphon Pits, and at least 6 px inside that. Every other cell of `h`, `wl`, `wd`, `p`, `c`, `z` and the five
  temperature rasters is asserted unchanged; `h` and `wl` change only on the 641 moved cells. The painted JPEGs are
  re-encoded whole, as every edit's are, and the codec's round trip is not exact (up to 58 levels on `ct`), so the check is
  that away from the region (16 px) each map is **byte for byte the untouched map put through the same two encodes**. No
  river, vent or station lies in the edit.
- **The region renamed** in the page's defaults: `rmvmidbasin101` is now "The Slabfields" with a new note, and the Stalker
  Gate's note names it; a one-time reconcile (`krator.regMerged.5.1e3`) puts both on browsers that hold a saved list. **The
  id is kept** (a stable key). `extract_region.py` maps both names to its biome kit.
- `tests/test_smodel.py` section 15 checks the name, the five crests, the Anvil's cliff and ramp, the two lakes and their
  basins, and the eight springs. (The test also reads the retired little demo's regions from `archive/little-demo` now:
  `openworld/little-demo` moved there on 2026-11-08, and the test had failed on `main` since.)

**Owed by the owner (this session wrote neither):**
1. **The live artifact's region database:** write `rmvmidbasin101` on the 5.1 canvas as the defaults hold it (name "The
   Slabfields", the new note, the points unchanged, `canvas: "5.1 (1821x1723)"`), as edit 1 wrote `rmvraoas90co7`; and
   `rmvstalkergate`'s note ("... Loom-Chasms, the Slabfields, and Siphon Pits ..."). The rest of the database is still on
   the old canvas (edit 1's note).
2. **Publish:** `python3 tools/scale-model/model/build.py --split`, then publish `model/dist/split/index.html` with
   `data-1.js` and `data-2.js` beside it to the artifact's URL (as version 91 was), and look at the page.
## 5.1 edit 8: `edit_518.py` (2026-11-12, run on main 2026-11-16 with the patera held): the pancake domes in Firebliss and round Korona

Written as 5.1 edit 2 (`edit_512.py`) on `claude/firebliss-patera-domes`; renumbered 8 at the merge into main. At the merge
main held a built Firebliss station 1 on the Great Firebliss Vale, the floor the patera takes over, so the owner chose
"domes only for now" (2026-11-16): the script runs with `PATERA_ON = False` and raises the ten domes and their records only.
The patera, the Holm, the heat low and the Tlahn Warra's new head are written in it, off. Below, the branch's text as it
planned the whole edit: read "edit 2" and `edit_512` as edit 8 and `edit_518`.

`python3 tools/scale-model/edit_512.py` edits `model/data` in place and writes `edit_512.report.json`; it refuses to run
twice (the patera's vent record is its marker). The plans are `biomes/firebliss/PLAN.md` sections 1a-1g and
`biomes/korona/PLAN.md`, "Amendment 2026-11-12" (the owner's decisions of 2026-11-12).

- **The Firebliss Patera** (a lava lake, Io's Loki Patera at Krator's size): the Great Firebliss Vale's floor taken over by
  an oval **48 x 32 km** round **181,1317.5** (semi-axes 12 x 8 px, long axis 6 degrees north of east), its crust flat at
  **2,240 m** over **282 cells (1,128 km²)**, dry land of a new climate class **`L`, patera (lava-lake crust)** (`#5a1a0a`,
  appended to `climate.json`'s classes so no index moves). Cut up to 2,370 m into the vale's walls; the shore stands at
  2,740 m or more all round (median 3,607 m): a lip of 2,740 m held on 71 cells where the vale ran out east and south-west
  (a fill of up to 441 m), eased back into the ground by 1.55 radii. The vale's tarn (60 cells at 2,280 m, WH) is gone.
  **The Holm**, the island: 12 x 9 km round 175.5,1315, 22 cells (88 km²), flat at 2,700 m. Heat 1.1 / 3.4 / 5.6 TW at
  1 / 3 / 5 kW/m² (the plan's arithmetic: 2.5-6.4% of Krator's 53-133 TW at the central flux).
- **Its climate:** the floor a heat island (mean 28 C, warm month 34, cold month 20, hottest afternoon 50, coldest night
  +8; 1,200 mm that flashes off the crust); **the heat low's rain ring**, +900 mm at its peak 8-24 km off the shore, nothing
  past 56 km (3,970 cells, mean 647 to 1,191 mm; most of it snow on the plateau), its classes kept (ET, EF, Dfc, Cfb: none
  dry; the script asserts it). The wind raster `wd` is not touched.
- **The domes** (a new key, `domes.json`, ten records): flat-topped, one to two cells of wall.

  | Dome | px | Across | Ground | Top |
  |---|---|---|---|---|
  | North Glass | 175,1302 | 12 km | 5,133 m | 5,633 m |
  | West Glass | 157,1324 | 10 km | 4,819 m | 5,269 m |
  | South Glass | 175,1335 | 14 km | 4,503 m | 5,053 m |
  | Ember Glass | 201,1331 | 8 km | 4,679 m | 5,079 m |
  | Gate Glass | 211,1305 | 10 km | 5,396 m | 5,846 m |
  | Korona 1, NW trench | 1007,490 | 14 km | -1,492 m | -892 m |
  | Korona 2, NE trench | 1131,494 | 12 km | -901 m | -379 m |
  | Korona 3, S trench | 1038,581 | 16 km | -852 m | -202 m |
  | Korona 4, SE moat | 1179,578 | 16 km | -103 m | 547 m |
  | Korona 5, N trench | 1071,430 | 14 km | -297 m | 303 m |

  None touches water or a river (asserted). Three dam a few upslope cells (pit cells in a 29-cell box: South Glass 23 to 47,
  Ember Glass 23 to 30, Korona 1 24 to 34, Korona 3 34 to 44): dome-dammed hollows, left dry.
- **The records:** the patera as a vent (`kind: patera`, `floor` 2,240, `radius` 16 km, `scale` 0.6: the page draws its
  lava disc, glow and smoke), and as a basin (`kind: lava lake`, `climate: L`, the Holm under `island`). **The Tlahn Warra**
  (`r_fb_central`) loses its first point, 190,1319, on the lava: it heads on the east lip at 199,1323 (bed 2,292 m), 306 km
  instead of 326. No settlement and no region record changes.
- **What moved:** heights on 677 cells (488 in Firebliss, 189 in Korona, 0 elsewhere: asserted); water levels on the 60 tarn
  cells; temperatures on 659 cells (`th`, `tl` 469); rain on 4,667, class on 556, zone on 98 (the sites, `reclimate`'s
  re-derived cells round them, and the ring). Every other cell of `h`, `wl`, the five temperatures, `p`, `c` and `z` is
  checked unchanged; the painted maps (`st`, `t`, `rt`, `ct`) are relit and repainted round the sites and re-encoded.
- **With edit 513** (the Slabfields, Mid Basin, on another branch): the script reads whatever `model/data` holds and checks
  only its own cells, so whichever branch merges second reruns its script on the merged data (from a checkout of the other's
  `model/data`) instead of merging the binary rasters.
- `tests/test_smodel.py` section 15 checks the crust (flat, dry, class `L`), the shore over 2,640 m, the Holm, the tarn gone,
  the Tlahn Warra's head, the basin and vent records, the floor's temperatures, the rain ring, and every dome's flat top and
  height; section 13 now counts the five stratovolcanoes and the three remaining tarns. The test read the little demo's
  regions from `openworld/little-demo/`, which moved to `archive/`; it now falls back to `archive/little-demo/source/`.
- **Owed by the owner (not done in the session):** publish the page, `python3 tools/scale-model/model/build.py --split`,
  then `model/dist/split/index.html` with `data-1.js` and `data-2.js` beside it to the artifact's URL. **No database write
  is owed:** no settlement or region changed, and the page's defaults (`model/src/`) are untouched. If the owner settles
  the Holm, its marker is a new settlement (the page's default list and the live database, on the 5.1 canvas).

## 5.1 edit 7: `edit_517.py` (2026-11-11): Erewhon's lake as a caldera lake

First run as "5.1 edit 2" (`edit_512.py`) on the openworld-sites line (5e31f0ceb, 2026-11-11), which `gemini-trade` carries.
Main's own edit 2 is Godshearth's vents, and the rasters cannot be merged, so the edit was re-run on main's model (edits
1-6 in) as edit 7 on 2026-11-15, when `gemini-trade` was merged. Two changes from the first run: the Pleasure Dome's
landform stands at the Erewhon page's island with no shoal (the owner, 2026-11-11, d1555243e on
claude/clever-mirzakhani-030fd5), and Old Thalaba, the fishing village on the lake's north shore (key 5.1e12), is checked
dry on the new shore.

**The 2026-11-16 re-run** (the owner's map polish; it supersedes the first run's numbers below where they differ):
- "make a lake that's central, with a more irregular, atitlan-like shoreline but of similar size", then "can we make the
  lake a little narrower and move it more toward the center of the valley? settlements can move with it" and "add one
  large oblong island in the middle of the lake". The lake is 66 x 25 px round **845,1504**, the old lake's middle (it was
  60 x 32 round 810,1499.5), its shore Atitlan-like (four harmonics of the ellipse, their phases chosen so Erehwon's
  bench, the Alph's head, every isle and Old Thalaba's shore hold): 1,175 wet cells (4,700 km2), 937 m deep at most.
  Every point drawn against the first lake moves with it, keeping its place against the shore (`move()`): Erehwon to
  **841,1517**, Old Thalaba to **860,1496**, the volcanoes to 829,1526 / 856,1532 / 881,1526 (11-13 px back), the
  Pleasure Dome's landform to 840.9,1516.8, the west stack to 816.8,1495.6, the small isles to whole cells (bay
  844.1,1511.5, west 831,1499, east 864,1503). The great isle gives way to **the long isle**: 24 x 8 px (48 x 16 km)
  on the lake's axis at its middle, 300 m over the water (145 cells); every isle's shallows reach ~2 px.
- The moved lake's north-east shore borders the Vale's lowland (a north river's valley meets it ~30 m over the lake), so
  the check is that the outlet is the lowest way out by 20 m (`RIM_MIN`; blocked, the lake would spill at -491.6 m), not
  a caldera closed 200 m all round; the Vale's floor keeps 6.5 cells off the shore (`VALE_S`), a whole wall between.
- The Beacon's shoulder (the owner, 2026-11-16): moving the lake east carried the south horst's lowering onto the knoll
  the Order of the Beacon's head house stands on (853,1540; settlements/beacon/PLAN.md), from 863 m to 324 m. An oval
  round 854,1540 (6 x 10 px, `BEACON`) is kept out of it, so the knoll (863 m), its crown (885 m at 854,1540), the
  saddle (849 m at 854,1538) and its spur stand as the plan measured them; the lamp at 22 m clears G1 by 32 m, the House
  of the Tempest by 25, the Golden Tears' camp by 28, Tuatara by 38 and the south watch fort by 35. Its pin is
  `sbeacon00001` (SETT_ADDED 5.1e13).
- `edit_517_crease.py` (after the edit): the straight crease in the heights across the Twins' north-west (985,1419 to
  918,1493, a 150-350 m slope break over a cell) and along the south edge of an old stamp round Qiblai's basin (y
  1639-1640) blended toward a 1.3-px blur within 2.5 px; temperatures lapsed, the paint relit.
- `edit_517_paint.py` (last): the old lake's bed, dry now, painted again from the land round it, its relief put back
  (it kept its water colours: "you can still see the outline of the old lake"); and the straight edges of edit 7's box
  and of the old stamp round Qiblai's basin blurred across themselves only (2.5 px, fading within ~6 px), the texture
  along them kept ("a rectangular outline").
- `edit_517_alph.py` (last; the owner: "make sure the river alph still connects the two lakes"): the Alph's course
  stopped 7 px short of Qiblai's lake (-1,685 m) in its gorge's slot (-2,025 m), its record's mouth naming a lake of
  -1,706 m on dry ground (both so on main before edit 7). Its course now goes on to the lake's shore (941.3,1591.8; six
  cells cut to the slot's floor, the river drawn) and `to` names the lake at 942,1593. It runs from Erewhon's lake
  (head 876.9,1511.7 at -520 m) to Qiblai's, falling all the way.
- `edit_517_gorge.py` (last): the "slot" was not a slot. The gorge below Theodiga falls from about -616 m to -1,530 m at
  the lake; only the cells of r070's recorded points had been cut to its old bed (-2,025 m), single-cell pits 400-1,500 m
  deep. The owner, 2026-11-16, chose to fill them ("Fill pits, river falls"): ten pits raised to the lower of their
  course neighbours, the course then falling all the way (the cut to reach the lake raised to fall on), the beds sampled
  again: the Alph falls from -558 m below the breach to -1,537 m at Qiblai's lake's shore, ~150 m over the water.
- `edit_517_pher.py` (after the re-run, 5f659c054; records only, no raster change; the owner, 2026-11-16, for Phēr at
  843,1491: "give it a headland and cove; give it a small stream", "coined name"; `settlements/pher/PLAN.md`):
  - Phēr's headland: two `island` records from the shore's bend west of the town (840.65,1491.2 and its tip 841.05,1491.65).
  - The cove's east point: an `islet` at 842.75,1492.15.
  - The stream, **Swīṭ Siṭrīm** (`r_pher_swit`, "sweet stream"): about 2 m³/s, 29 km. It runs from springs at the
    scarp's foot (842,1477, ~130 m) down the 842 column across the rim plain, then down the wall to the cove (842.25,1491.55).
  - The pin is `spher0north1` (SETT_ADDED '5.1e13', and in `defSetts` for `cut_site.py`).
  - `tests/test_smodel.py` section 17 checks them. The open world stamps the landforms with `core/world/41l-world-landforms.js`
    (`openworld/xanadu-north-shore`).
  Written in the Phēr plan's session (claude/pher-plan-55d3f2, f7834e394) and re-run here after `edit_517_gorge.py`.
- `edit_517_pher_rim.py` (after `edit_517_pher.py`; a raster edit; the owner, 2026-11-16, Phēr's question 17: "do (a)"):
  Phēr's page (its ground in `openworld/xanadu-north-shore` since its step P7) has the caldera wall's top at 0 m and the
  rim plain rising ~7 m a km inland; the model's plain behind the same stretch fell at the same rate but ~40 m lower, so
  the Swīṭ Siṭrīm reached the town under the page's plain. Every dry plain cell north of the wall's top (rows 1485-1493
  along columns 830-855) is raised by 40 m, full within 5 columns of the stream's 842 and two cells of the top, fading to
  nothing 11 columns along and 8 cells (16 km) north: 166 cells, the stream's column now +10 m at the lip (was -30 m) and
  still falling to the wall. The stream's bed is recomputed on it (edit_517_pher.stream), `r_pher_swit.rim_lift_m` set;
  the temperatures lapsed and the paint relit as `edit_517_crease.py` does. `tests/test_smodel.py` section 17 checks it.
  Regions over this ground re-cut after it: `openworld/xanadu-north-shore` (done in the Phēr plan's session) and
  `openworld/xanadu-oidong-highrift` (its box holds it). Written and first run in the Phēr plan's session
  (claude/pher-plan-55d3f2). Re-run here after `edit_517_pher.py`.
- Run order from the pre-edit model (055bc43ce): `edit_517.py`, `edit_517_crease.py`, `edit_517_paint.py`,
  `edit_517_alph.py`, `edit_517_gorge.py`, `edit_517_pher.py`, `edit_517_pher_rim.py`, `edit_517_vale_ring.py`.
- `edit_517_pher.py` (after the re-run, 5f659c054; records only, no raster change; the owner, 2026-11-16, for Phēr at
  843,1491: "give it a headland and cove; give it a small stream", "coined name"; `settlements/pher/PLAN.md`):
  - Phēr's headland: two `island` records from the shore's bend west of the town (840.65,1491.2 and its tip 841.05,1491.65).
  - The cove's east point: an `islet` at 842.75,1492.15.
  - The stream, **Swīṭ Siṭrīm** (`r_pher_swit`, "sweet stream"): about 2 m³/s, 29 km. It runs from springs at the
    scarp's foot (842,1477, ~130 m) down the 842 column across the rim plain, then down the wall to the cove (842.25,1491.55).
  - The pin is `spher0north1` (SETT_ADDED '5.1e13', and in `defSetts` for `cut_site.py`).
  - `tests/test_smodel.py` section 17 checks them. The open world stamps the landforms with `core/world/41l-world-landforms.js`
    (`openworld/xanadu-north-shore`).

- `edit_517_pher_rim.py` (after `edit_517_pher.py`; a raster edit; the owner, 2026-11-16, Phēr's question 17: "do (a)"):
  Phēr's page (its ground in `openworld/xanadu-north-shore` since its step P7) has the caldera wall's top at 0 m and the
  rim plain rising ~7 m a km inland; the model's plain behind the same stretch fell at the same rate but ~40 m lower, so
  the Swīṭ Siṭrīm reached the town under the page's plain. Every dry plain cell north of the wall's top (rows 1485-1493
  along columns 830-855) is raised by 40 m, full within 5 columns of the stream's 842 and two cells of the top, fading to
  nothing 11 columns along and 8 cells (16 km) north: 166 cells, the stream's column now +10 m at the lip (was -30 m) and
  still falling to the wall. The stream's bed is recomputed on it (edit_517_pher.stream), `r_pher_swit.rim_lift_m` set;
  the temperatures lapsed and the paint relit as `edit_517_crease.py` does. `tests/test_smodel.py` section 17 checks it.
  Regions over this ground re-cut after it: `openworld/xanadu-north-shore` (done in the Phēr plan's session) and
  `openworld/xanadu-oidong-highrift` (its box holds it). Written and first run in the Phēr plan's session
  (claude/pher-plan-55d3f2).

- `edit_517_vale_ring.py` (after `edit_517_pher_rim.py`; a raster edit; the owner, 2026-11-17: "something like that kind of
  effect [Lake Atitlán, the World Menagerie] with the Lake of the Vale, but with the rise to the mountains not quite as
  steep. they should be visible though, and come up the lake in places"; "Whole lake"): the lake (-520 m, ~140 x 60 km,
  round its island) was ringed by a ~300 m wall and a plateau 500-600 m over the water. Procedurally from the lake's own
  shape (SEED 51717): a range 10 km back from the water, 480-820 m over the ground, its height wandering round the ring;
  17 massifs on it one every 20 km of the ring, 800-1,250 m over the ground; 12 of them with a spur running down to
  the shore and ending 150-260 m over the water. Every pin and site on the lake (Erehwon, Ōlḍ-Thalaba, Phēr, Māuṭh,
  Ḍāiyar, the Qol ford and head) keeps its ground (Phēr's within 2 cells: its page climbs to meet the range) and every river reaching the lake its valley; the water and the
  island are untouched. 3,436 cells; 8 km out the land now stands ~1,000 m over the water (was ~500), peaks to ~1,600 m.
  Temperatures lapsed, paint relit; `DATA.landforms.vale_ring` marks it run. `tests/test_smodel.py` section 17 checks it.
  Re-cut after it: `openworld/xanadu-north-shore`, `openworld/xanadu-oidong-highrift`; the lake towns' pages (Erewhon,
  Kirstabal, Ōlḍ-Thalaba) refit to it in their own sessions. Written and first run in the Phēr plan's session.
  **Rewritten the same day (v2), and run in its place** (on the data from before the first run), the owner: "can we
  enhance the mountain profile by making the lake longer and thinner? ... the rougher terrain around the lake now to
  continue and continue to slope upward to the edge of the vale ... clearly defined valleys that slope to the lake, but
  will also have mountains that come closer to the lake"; asked, the south shore comes in, the lake reaches west, the
  island stays (narrower), the edge is the lake basin's rim. Now: (1) a warp, column by column, pressing the lake north to
  0.62 of its width (the north shore fixed, the south rim moved whole for 10 cells and eased back over 20; every raster
  and record moved with it, Erehwon's pin to 841,1507.64: `SETT_MOVED` 5.1e14); (2) an arm west from px 816 to a tip at
  792 (r613 and r753 end on it); (3) the basin rising from the shore to its rim's height, ribbed by a ridged field; (4)
  the range 3.8 cells back, massifs 3-6.5 cells out with spurs to the shore; (5) every river's valley kept and 12 more
  cut from the rim to the shore. The lake is 180 x 48 km (was 142 x 62); 8 km out the land stands ~850 m over the water,
  28 km out ~980 m; no spill; every pin keeps its ground. `edit_517_vale_ring.report.json`; section 17 checks it.
  The report keeps the warp's columns (`warp`; `Warp.from_report()`), since the lake it was built on is gone after the
  edit: section 19 (edit_517's caldera lake) reads edit_517's shapes through it (each cell's old row, each old point's
  new row) and takes the arm as the lake's own water. Under it, three of section 19's bounds give: the east volcano 16
  cells back (15), the Alph's head within 3 cells of the pressed tip (2), the Vale 380 cells in its band (450: the
  basin's east ridge takes its west edge).

**5.1e12 (2026-11-16, records only)**: the owner, "we can move thalaba to the mouth of godshearth and put a new village
on the lake in its place": Thalaba (`shvo49k0y2`) moves from 825,1481 to 840,1463, where Godshearth's spillway gorge
opens, and becomes a town of ~2,400 (SETT_MOVED); Ōlḍ-Thalaba (`soldthalaba1`, village, ~600) takes the old shore at
825,1488; and Lāiṭwāl (`slaitwal0001`, the Light Wall, town, 1028,1653, ~5,000), the Opal Valley town and seat of the
Ōpal-Bhālī province (settlements/lightwall/PLAN.md, step L0), is added (SETT_ADDED). Nearest pins: Erehwon 127 km from
Thalaba and 69 km from Ōlḍ-Thalaba; Gemini's Opal Valley Mines 27 km from Lāiṭwāl.

`python tools/scale-model/edit_517.py` edits `model/data` in place and writes `edit_517.report.json`; `--dry` computes
and prints the report without writing; it refuses to run twice (`DATA.landforms` is its marker). The owner's decision of
2026-11-11: one great lake on the pattern of Atitlan, about 120 x 65 km, caldera walls all round, a chain of volcanoes
along the south side set back from the shore, and a few islands. Everything moves inside the box x 758-918, y
1464-1556 (the old lake's box, 774-906 x 1482-1534, with the volcanoes' margin); heights and water 3 cells inside it,
and every raster (heights, water, the five temperatures, rain, class, zone) is checked unchanged outside it.

- **The lake**: a smoothed ellipse 60 x 32 px round 810,1499.5 on the old lake's axis (15 degrees south of east), in the
  west of the old basin: 1,495 cells (5,980 km2; the old lake 2,197), 121 x 66 km, at -520 m. Its bed is a caldera bowl,
  60 m deep at the shore and steepening to about 945 m in the middle (bed -1,465 m). The walls rise from 20-80 m over
  the water on the shore to about 350 m one cell back and 500 m two cells back (no higher than 80 m over the lake on the
  shore, then 300 m a cell: the old horst stood 1.5 km at the water), with a bench behind them on the north and west that
  slopes back to the lake, so the escarpment behind holds no trench.
- **The south rim and the volcanoes**: the horst between the lake and the Lizardman Rift lowered to a caldera rim (its
  height over the lake compressed as 700 ln(1 + h/700): 3.3 km fell to 0.8 km), and on it three stratovolcanoes,
  straight-sided cones 5.5 px in radius, summits 13-14 px (26-28 km) back from the shore: west 794,1525 (2.0 km over the
  lake), middle 819,1530 (2.3 km), east 843,1523 (2.5 km), each with a summit crater. Not vents (`DATA.vents` would
  light and smoke them); in the report.
- **Erehwon's new site** (reported; the settlement record moves separately): **805,1516**, a bench on the south shore
  between the western and middle volcanoes, -497 m; behind it the town's climb (-415 m), a 90 m step (the grey cliff),
  the palace plateau (-325 to -305 m), then the mountainside (-210, -20, +180, +370 m at 5-8 cells back). The old pin
  (800,1503) is under the lake.
- **The Vale**: the old basin east of the lake's east tip, filled (up to 1.95 km over the old bed) to a floor falling
  gently to Theodiga: the river 0.35 m a px (-522 m at the lake to -546 m at r070's old head 903.5,1529.5), the floor
  rising about 2-3 m a px to its sides (-497 m near the lake, -535 m near Theodiga). Cfa, ~900 mm, +25 C (32/18).
- **The outlet**: the Alph (`r070`) now rises at the lake's east tip (840,1503; sill -521.8 m), crosses the east wall in
  a V-gorge and the vale, and passes Theodiga's broken dam by a breach west of the pin (1531,905 to 1541,912, -548 to
  -568 m; two of r070's old -2,025 m slot cells there raised to the bed). Theodiga's pin (908,1535, -495 m) is the dam's
  standing crest. The old lake stood 32 m under the dam's sill (-488 m): closed in the raster. DATA.outlets gains the
  outlet. The north shore's rivers (`r613`, `r753`, `r492`, `r272`) are cut through the wall and end in the lake; the
  vale's wadis (`r488`, `r616`) cross the floor to the Alph; their records' courses, beds, lengths and mouths follow.
  `r442` (joining `r272` far up) and `r683` (into the Alph at the dam) are unchanged.
- **Islands**: four of one to four cells (113, 64, 100 and 45 m over the lake; the bay isle 16 km off Erehwon), and two
  sub-cell islands as landform records, `DATA.landforms` (`model/data/landforms.json`, `{format: 'krator-landforms',
  version: 1, landforms: [{id, kind: 'island', px, py, r_m, crest_m, water_m, note}]}`, crest absolute) for core/world to
  stamp at 1:1: `lf_pleasure_dome_isle` (805.035,1515.6935, the Erewhon page's island, ~220 x 110 m, 14 m over the lake,
  about 0.6 km off the quays; no shoal, its cell is the shore bench) and `lf_west_stack` (its cell held as a 40 m shoal).
- **Checks**: the lake's bed filled to its way out spills at the outlet's sill (-521.8 m); with the outlet's gorge
  blocked, not under 340 m over the level; no new pit in the box (a few hollows at the cones' feet and on the vale floor,
  up to 63 m, filled); every settlement pin in the box but Erehwon's unchanged (Theodiga, Tuatara). Temperatures lapsed
  with the surface; the cells that turned to land take their land twins' (place and height), new water the lake's; rain,
  class and zone by `climate.reclimate`; the paint relit and retinted, the lake and the vale painted, the Alph drawn.
  DATA.basins gains the lake (a through lake).
- `tests/test_smodel.py`: section 12's lake and Erehwon check moved to the new lake; section 19 checks the lake, its
  walls, the volcanoes, the islands, the Pleasure Dome's landform, the Alph's head, the vale and the rivers' mouths.
- The Erehwon record moved to 805,1516 with the openworld-sites line's pin batch (SETT_MOVED 5.1e6), and to 841,1517
  with the lake (SETT_MOVED 5.1e12, which runs after 5.1e6).
- **Left for later**: re-cutting `openworld/xanadu-oidong-highrift` on this model, the Erewhon page's world coordinates,
  and the stale basin record at 922.8,1527.7 (-759 m, outside the box).

## 5.1 edit 22: `edit_522_reshape.py` (Gemini 2026-11-13; run as claude/gemini-trade-reconcile's edit 8, `edit_518.py`, 2026-11-17): the geology reshaping

(Renamed when that line merged into claude/integration-4 on 2026-11-23: main's own edit 8 is `edit_518.py`, the pancake
domes. Its Firebliss domes were left out there: main's edit 8 built the same domes, `DATA.domes`. See "The 2026-11-23
re-run".)

Gemini's map reshaping for the 5.1 geology (`openworld/GEOLOGY-STATIONS-5.1.md`, the six KSTRATA 5.1 recipes), written
as its own `edit_517.py` on `gemini/scale-model-517-reshape` (4a8b14e7f, off claude/integration-3 at 930e5c920) and
re-run here as edit 8 after Erewhon's lake and Phēr's edits (the owner, 2026-11-17: "apply gemini's geology-based
reshaping"). Unchanged but for its number and two fixes: it read `DATA.landforms` as a bare list (the file did not exist
on its base) and now reads and writes the `{format, version, landforms}` file; and the Arch's horsts were regular sine
bands (concentric round Crookshore, straight diagonals in the Double Delta) that drew stripes across the land (the owner:
"i don't like that diagonal artifact by crookshore"), so they are now an irregular flat-topped block field from their own
generator (rng 5181, every other pass's noise unchanged), each zone's edges fading over 10 px instead of 4. Six passes, each keeping settlement pins
(1-px halo), biome station sites (2 px), vents and the edit 1-6 polygons fixed:

1. **Spider Lake** (1289,213.5): a secondary ejecta crater (59 x 43 px ellipse) round the lake at 1,460 m, a NW
   boulder-breccia rampart sealing the Ria divide (>= 1,850 m at 1252,175), a SW bedrock spillway for `9102` through
   1246,232, and strictly falling beds on 9101, 9102, 9106 and 9109.
2. **The SE Tharn crater** (1375,1525) on the SE outer wall: 108 km, floor 6,880 m, rim 7,950-11,400 m, a 24 km
   cryo-fumarole tarn at 6,910 m, its vent ("Tharn Cryo-Fumarole Cauldron") and basin.
3. **The Arch**: onshore flood-basalt horsts across SW Crookshore and NE Double Delta / N Ria, two drowned 24-26 km
   ejecta bays in Crookshore (115,616 and 176,643), and the Copper Tarn's crater collar with a verdigris tint (147,1148).
4. **The n semiarid dam-relic salt lakes** (~716,420 and ~872,442): wave-cut benches at +60, +140 and +230 m round
   them, salt-lake basin records, and bright evaporite strandline rings.
5. **The Ring Isles**: carbonate benches (+8 to +35 m) and turquoise shoals (-2 to -18 m) outside the tower-karst cores,
   and Port Goto (920,703) dry with harbour water beside it at 920,704.
6. **Firebliss**: three flat-topped obsidian pancake domes (18-22 km, 380-490 m relief) as landform records
   (`kind: 'pancake_dome'`, which core/world's stamper does not know yet and skips); planar normal-fault footwall facets
   along the Rift Rim's scarps; and the 2-cell neouterwall cauldron shore-apron alignment owed from f124d9ff5.

37,442 height cells moved, 1,372 cells changed wet or dry, 13 landform records in all; the worst dry river climb 26.2 m
(`r_lab_chaos_n`). Temperatures lapsed, rain, class and zone reclimated, the paint relit; `edit_518.crops.jpg` holds
the before and after crops. `tests/test_smodel.py` section 20 holds Gemini's checks. With it, the two north-east outer wall
station bases (garnet, vitreous) that failed before now pass: 290 checks, no failure.

## 5.1e11 (2026-11-15): Gemini's trade branch reconciled with the map (no raster change)

The owner, 2026-11-15: "reconcile the map edits to your version of the map (don't lose the new polygons or
settlements, but do bear in mind we don't need duplicate settlements)", and pull in the `gemini-trade` branch's work.
That branch's map is `openworld/world-pins-gemini.json` (Gemini's merge of the live map with its own pins and types).
Read against the page's defaults and the live artifact database (2026-11-15), and written as page defaults under the
reconcile key `5.1e11` (`krator.regMerged.5.1e11`, `SETT_ADDED`/`SETT_MOVED['5.1e11']`). The full list is in
`reconcile_5.1e11.json`.

- **Settlement types**: `town`, `fort` and `inhabited ruin` join SETT_TYPES, each with its glyph and key entry (the owner
  asked for town and fort on 2026-11-12; Gemini's map uses all three). The Tabist town already used `town`.
- **Polygons**: the 25 the owner drew on the live map (Hookfleet, Frogmen, Tiguantin, Jabal Shiekdom, Kimr, and twenty
  biome and geographic ones) and Gemini's Andaru; e badlands, NW outer wall, s highlands and arachnoid canyons take the
  live map's shapes. Six of the live polygons redraw ground an older default already names, and both are kept, as
  plans and tests read the old ids: ria valley (`rmvriavalley` / `rmwetlrvemher`), the arch (`rmvthearch` /
  `rmwetfxp9qgeu`), copper glacier (`rmvcopperglacier` / `rmwetaguz7zhe`), Tharn Uplands (`rmvtharnuplands` /
  `rmwgv03cawwvm`), double delta and Delta, the crook and crookwash/crookhead. Also NW outer wall twice
  (`rmuqm8dxeuvhi`, `rmwgv3ot4jv87`). For the owner to settle.
- **Settlements, 98 added**: the 34 the owner placed on the live map; 35 the owner approved through the queue
  (openworld/TRADE-SCOPE.md: the eastern highlands harvesters, Pit-Head 04, the Coyote village, Baelu B1-B5, Korona
  K1-K10, E1-E4 and N1-N5, the desert villages W1-W8); 29 of Gemini's own (with Gemini's `polity`).
- **Retyped to fort** (Gemini's types, the owner's fort type): Bastion, Fort Vaklu, Strongwall, Tallhouse, The Gate,
  Tzunfort, Veil. Gemini's other retypes (cities and villages to towns, ruins to inhabited ruins, and its `polity` on
  the older pins) are not applied: for the owner.
- **Duplicates dropped**: Gemini's copies of the queue's pins keep Gemini's ids, so its trade, population and road files
  still point at them (Guari is the eastern highlands harvesters, `s5p5j083tj`; Siphon Maar Works is Pit-Head 04,
  `sk9e4psl4b`; Coyote Lake Village; Baelu North/Mid/South; K2, K7, E1), with the owner's names and positions. Kolli
  Oasis, Arfwai Oasis, the Xanadu Goldfields and the second Singing Gjar duplicate pins already on the page and are
  referenced nowhere. Catch Salt Works (`svhmyhf33w`) and Bowl Salt Works (`s0zgu7u6yb`) are the owner's held batch
  5.1e10 (Salt al-Ban, Solta): not placed; when it runs it takes those ids. The resource census's `new-singing-gjar` is
  the page's Singing Gjar Quartz (`s57rejd9iv`).
- **Checked**: no two pins within 3 px; every settlement id in Gemini's trade, population, fleet, road and network files
  is on the page but the two held salt works.

## 5.1 edit 3, Voth: `edit_513_voth.py` (2026-11-11): the Bay of Voth shrunk to Voth's page

*Renamed from `edit_513.py` on 2026-11-15, when claude/openworld-sites-24defd met the rerun line, whose `edit_513.py` is the
Firebliss Range. It runs on the merged model after `edit_517.py` (Erewhon's caldera, 5.1 edit 7), whose helpers it imports
and whose landforms it appends to.*

`python tools/scale-model/edit_513_voth.py` edits `model/data` in place and writes `edit_513_voth.report.json`; `--dry` computes
and prints the report without writing; `--terrain <out.npz>` gives the heights only; it refuses to run twice (the
`lf_voth_` landforms are its marker). Step V1 of `openworld/PLAN-VOTH.md`, on the owner's answers of 2026-11-11 (its
section 6). Everything moves inside the box x 718-800, y 995-1040 (heights and water 3 cells inside it); every raster
is checked unchanged outside it.

- **The water**: Voth's page water (`settlements/voth/src/10-core.js:87-117`, read, never edited) laid on the model with
  Voth's pin (742,1018) as the page's origin, its north (-z) as north, 2,000 m a px, sampled every 250 m. A cell is wet
  where the page's water covers half of it: 5 cells (741-743 x 1016-1018) for the bay, the narrows and the lake, 21 km2
  of water on the page; their beds are the page's depth profile averaged over the cell (-1,506 to -1,534 m). The strait
  is carried on its page bearing (~12 degrees east of north) to the open Ring Sea at the old bay's neck: 15 wet cells
  from 742,1015 to 745,1004, 25.7 km from the lake. The pin stays where it was, in the water (-1,515 m).
- **The old bay** (308 cells, 1,232 km2, bed about -1,537 m, south of its neck at y 1005) is land but for that water:
  289 cells, a field of the page's shore profile by distance to the water (2 m at the shore, 22 m at 700 m, 60 m by
  1.7 km) rising to hills of ~250 m 8 km off, with the page's own seventeen ridges in its frame, averaged over each cell:
  58-272 m over the sea (p10-p90), median 226 m.
- **The rim, all round**: eased from that field back to the old ground over 6 px (12 km), the rivers the edit does not
  move kept on their ground. The cells ringing the old bay stood 353 m over the sea at the median and 659 m at p90
  (cliffs within a cell of the water); now 250 m and 286 m. Voth's shore: 66 m over the water at the median of its
  cells. The southern scarp (to 1.7 km and more) stays behind as the backdrop, its foot eased.
- **The Turm** (`r029`) re-routed. It cannot reach the bay without crossing the Vindos (`r023`), which runs north into
  the eastern inlet's head between the Turm and the peninsula, so **the Vindos joins it**: the inlet's head (20 cells,
  y >= 1016, x 772-777) is filled to a small delta under the inlet's east cliffs, behind barrier hills 110 m high on
  the inlet's new head (the brayt and the Silvr Brük still reach the inlet). The Turm leaves its old course at 780.7,1019
  (the Silvr's confluence; every tributary kept), falls onto the delta, takes in the Vindos at 774.6,1019.2, and runs
  west through a valley cut in the peninsula and across the old bay's floor to the page's river and its mouth
  (742.44,1018.58: page 880,1160 m). Its bed is -1,475 m at the confluence, falling 0.4 m a km to sea level at the
  page's frame; the page's last 5.3 km at sea level. 117 km long (was 46), 289.4 m3/s (131.9 + the Vindos's 157.5),
  16,958 km2, 77 m wide, order 4, Voth on it.
- **Records**: `DATA.landforms` (kinds `water`, `shelf` and `island`; `px`/`py` and heights absolute as edit_512 wrote
  them): `lf_voth_water` (the page's ten circles and capsules in px with their radii, the 210 m smooth minimum: the
  shore core/world can rebuild at 1:1), `lf_voth_narrows` (1,120 m), `lf_voth_strait` (680 m, 25.7 km, its cells),
  `lf_voth_shelf` (70 m wide, 1.2-4.8 m deep, off every shore), `lf_voth_river` (the page's river, mouth first, 80-170 m
  on a floodplain of 260-1,160 m) and the seven islets `lf_voth_isle_1`-`7` (12-20 m over the water). `DATA.basins`
  gains Voth's lake (a through lake at -1,500 m, 21 km2, 52 m deep); `DATA.outlets` its strait.
- **Checks**: the lake's bed filled to its way out spills through the strait (-1,508 m) and, with the strait blocked,
  not under 77 m over the sea; no new pit in the box (51 cells filled, at most 36 m, 15 of them old pits the edit
  reached); every pin in the box but Voth's unchanged (Torus); no river that ends in the sea ends on new land.
- **Climate**: temperatures lapsed, the new land taking its land twins' (31 C mean); rain, class and zone by
  `climate.reclimate`. The new land is **XA** (hypertropic jungle, over 1.85 atm), as the model gives all land under
  about -1,170 m; Af, Am and Aw stay on the old rim. The paint relit and retinted, the old bay's water paint softened
  (its surf lines would show the old bay) and repainted for its climate, the Turm drawn.
- `tests/test_smodel.py` section 16 checks the water, the strait to the sea, the old bay as low land, the low shore, the
  Turm's mouth, flow and confluence, the delta, the records and Torus. Sections 2 and 7 now read the little demo's
  sources from `archive/little-demo` (retired there from `openworld/`).
- **Left for later**: Voth's ground handed to core/world (V2), the region `openworld/voth` (V3), core/world's stamp of
  the landforms; the live map database (on the old canvas).

## 5.1e14 (2026-11-22): Gemini's settlement stages and pins (no raster change)

`gemini/pins-and-settlement-stages-5.1` (3d720120a and 9163bdfe7, 2026-11-13/14: 149 regions, 191 pins, ten pin stages)
merged here (the owner's step 5, "merge in gemini scoping branch and crook/ria work", relayed by the build coordinator).
5.1e11 had already taken 63 of its 69 new pins and all its new regions (gemini-trade carried them); this takes the rest:
- **The page**: its ten stages in hierarchy order with their own colours, strokes and sizes (city, town, village, fort,
  outpost, cavern, arcology, inhabited ruin, ruin, ruined arcology), a filter pill each, labels by zoom and stage, the
  filtered count, "Import JSON"; `geology.py` and `ancient_roads.py` count an inhabited ruin as a ruin.
- **Stages**: 40 pins take the stage `openworld/populations-gemini.json` gives them (towns from villages and cities,
  inhabited ruins from ruins, forts from outposts and ruined arcologies); Thalaba stays a town (the owner moved it,
  5.1e12) and Amaro a city (Shumar's capital on `origin/shumar/amaro-urundashi`).
- **Regions**: the six coarse ones the Ria Valley and Crook breakdown replaces deleted (ria valley, double delta, the
  arch, the crook, copper glacier, tharn uplands; Gemini's own `regMerged.5.1e10` does it in browsers); the Lesser Throne
  and outland gate take Gemini's kinds; the dome, compass hills, weeping valley and copper glacier its notes. Not taken:
  its emptied Firebliss note and its Stalker Peaks note (which says edit 3 for edit 5). 149 regions.
- **Ids**: the four duplicates take the ids Gemini's population data keys (`gem_palewharf` -> `spalewharf01`,
  `gem_godsgate` -> `sbabalhawa01`, `gem_twins_pass` -> `sthetwins01`, the owner's `smgxtultfq` -> `sxangold01`), and
  Port Tobin's two pins become one (`skwl1d2hdu`, moved by Gemini to 956,943; gemini-trade's `s06eu913kl` dropped). A new
  `SETT_DROPPED` reconcile removes the old ids from browsers that hold them.
- **Moves**: Port Goto to 920,703 (edit 8's harbour), and Gemini's own Peak Coyote Plume-Camp and Gate Tarn Mires by a
  few px. Not taken: Gemini's unexplained moves of Amaro and Driyan, and of the Siphon-Ropers' camp (`sk9e4psl4b`, at
  the queue's station 3 site).
- **Names**: the owner's "(to be named)" pins keep their placeholders (as in 5.1e11); Gemini's names for them (Baelu
  North/Mid/South, Guari, Coyote Lake Village, K7, K2, E1, Xanadu Goldfields) are in their notes. Empty notes take
  Gemini's; polities fill from the population data.
- **Held**: the two salt works (`svhmyhf33w`, `s0zgu7u6yb`), the owner's batch 5.1e10.
- **5.1e16 (2026-11-23)**: Gemini drops the "Tabist town (to be named)" (`seur98e8mv`, 1285,655) as a duplicate of its
  Tabisti city Sfenops (`sn98ob5duu`, 1282,663, 17 km off); the owner: "Merge them". Sfenops stands where it was and
  takes the Tabist town's description in its notes (SETT_MOVED 5.1e16); the old id leaves the defaults and its add batch
  and is cleared from browsers (SETT_DROPPED 5.1e16). `openworld/resources-settlements.json` and `trade-goods.json` name
  Sfenops for it (eight places), the two docs say so; geology and the ledger re-baked.
- **Re-baked**: `kits/resources/data/geology.json` (`geology.py --cell 4`, then `--lodes`), `data/ledger.json` and
  `godot/golden-field.json` (`test-res.js --ledger`), and the Godot test copies (`godot/tools/sync_core.py`).
- `tests/test_smodel.py` section 21 holds Gemini's stage checks, adapted.

## 5.1 edit 9: `edit_521_strongwall.py` (2026-11-23): Strongwall's slot and pit, its watch posts, the House of the Tempest

Strongwall's W0 and V0 (`settlements/strongwall/PLAN.md` on claude/strongwall-plan-c1ee33; asked 2026-11-16, the owner
said yes to asking 2026-11-23). Numbered 521 because Shumar's branch holds 519 and 520.
- **The slot kept.** The owner kept row 1641's fault trough (x 913-922) as the fort's natural moat on 2026-11-16, on
  the model before `edit_517_crease.py`. That edit's blur along Qiblai's old stamp edge (y 1639.5) half filled it the
  same day (the trough's floor rose 100-270 m) and moved the fort's bench. Rows 1638-1641 go back to their heights before
  the crease from x 904 to 922, fading to today's over 923-927: 316 m at 913, -356 m at 918, the fort's cell 755 m. East
  of 927 the crease stays.
- **The pit** at 913-915, 1633-1635 (to -351 m, the old pin's cell) filled from its rim: 431-472 m, the bench's level.
- **The pins** (reconcile 5.1e15), all Xanadu Sultanate: the six watch posts, outposts (the Brow G1 917,1648; the Cold
  G2 911,1653; the Lode G3 915,1664; the Fan R1 906,1635; the Bench-end R2 905,1626; the Rift R3 894,1624), the House of
  the Tempest (886,1619, a village: no monastery type) and its west-brow lookout (879,1618, an outpost). The Golden
  Tears' house is not a pin on the model (nothing at 913,1641); Strongwall's own pin is at 912,1640 already.
- **Checked** (`edit_521_strongwall.report.json`; a 10 m tower at each end, the earth's curve with refraction 0.13):
  each pin's ground is the plan's (3,455, 4,137, 5,046, 585, 446, 362 m; the monastery 519, the brow 153). G1 sees the
  fort (+14 m), G3 sees G2 (+13), R1 the fort (+12), R2 R1 (+14); G2 to G1 and R3 to R2 are marginal (-0.3 and -0.2 m;
  the plan's +2 m: a mast a few metres taller). The monastery sees the fort (+13), G1 (+20), R1 (+13) and R2 (+12);
  R3 is marginal (-9 m; the plan's +3); G2 and G3 are behind the scarp. The lookout sees G1 (+17), not the monastery's
  crest (-127 m: the plan's relay).

**5.1e17 (2026-11-23, records only)**: the Marches' two watch forts, from the Marches forts session
(claude/vibrant-hopper-3x8lwi c6688875, `settlements/marches`, `MRF.pins()`), relayed by the build coordinator: the west
watch fort (`smarchw0001`, 818,1531, 289 m on the slope above Erewhon's lake) and the south watch fort (`smarchs0001`,
843,1546, -213 m on a spur over the Rift, 23 km south of the Beacon), forts of the Xanadu Sultanate. Their proposed names
(Wesṭ-Wāch, Sāuth-Wāch) wait for the owner and are in their notes. Both dry; geology and the ledger re-baked.

**5.1e18 (2026-11-23, records only)**: the Sultanate's gold mines (`sxangold01`, the owner's `smgxtultfq` until 5.1e14,
911,1665) take the owner's name **Kōlḍ-Lōḍ** (relayed by the build coordinator: "Yes, rename it"), as the Xanadu works'
tune names them (claude/xanadu-works-a7). SETT_MOVED 5.1e18 renames them in browsers; geology and the ledger re-baked.

## The 2026-11-23 re-run: claude/gemini-trade-reconcile on claude/integration-4 (step 1)

The single scale-model re-run (the build coordinator, owner-approved), on claude/scale-rerun-1123 from claude/integration-4
at cf7e849a2. The line held main's model (dc15601bc, then main's Slabfields and pancake domes, the Slabfields' stations,
the Bay of Voth's edit) and the vale ring's records without its rasters; claude/gemini-trade-reconcile (8c0d4bece) held
the Beacon's knoll, the Phēr rim, Gemini's reshape and its horst fix, and Strongwall's edit. Both from dc15601bc:
- **Rasters**: every cell that line changed and the integration line did not took that line's value (paint as the
  difference, the JPEGs written with their own tables); where both changed (198 height cells: the Slabfields, and the
  Firebliss domes both built) the integration line's stands; Gemini's Firebliss domes (pass 6a) were left out with their
  three landform records (main's edit 8 has the same domes as `DATA.domes`). Rivers, landforms by id; basins, outlets,
  vents and `climate.json`'s lists as three-way record sets.
- **The vale ring** (`edit_517_vale_ring.py`, after the Phēr rim) re-run on the merged model: its records already on the
  line (r070, r613, r753, the two isles, `landforms.vale_ring`, Erehwon's default) set back first so it wrote them once.
  It moves no other pin's ground (the Beacon, the Marches forts, Theodiga, Tuatara: 0 px); Erehwon 841,1507.64 again.
- **Gemini's landforms** (`edit_522_reshape.py`'s five) were written as `px: [x, y]`; normalised to `px`, `py`.
- **Pins**: the line's positions for Erehwon, Longsong (1228.88,1621.23), Strongbow (1001,1596) and Marr (926,1014),
  with this line's stages and polities. **Port Tobin** follows the line (Marr's session): `s06eu913kl` at 956,944, a
  town; 5.1e14's drop of it is undone and `skwl1d2hdu` dropped instead (SETT_DROPPED 5.1e19). The line's moved key
  5.1e14 (Erehwon) clashed with 5.1e14's stages: its record is in **5.1e19**, which holds every pin this merge moved.
  The line's `60-settlements.js` held the vale ring's Erehwon note with unescaped quotes (a syntax error on the page):
  written escaped now. A repeated `'5.1e12'` key in SETT_MOVED removed (the same records twice).
- `test_smodel.py`: both lines' sections (15b, 15c, the vale ring's; 20-22, with section 20 for edit 22 without its
  domes and section 21's Port Tobin the line's). 338 checks pass, none fail.
- **Step 2**: Shumar's Amaro gorge (`edit_520_amaro_gorge.py`) run on the merged model; its moved key 5.1e20 last.

### Step 3: continental-scope and Crook/Ria, by the owner's order (2026-11-23, "Yes, that order")

Three of Gemini's designs re-shape the same north-west ground: the reshape (edit 22, on this line), continental-scope
(**C**, `freeze/continental-scope-1123` 045bd9308: the Iron Republic's Alps, the wave-0 hygiene batch, the Ria's hydrology
with Farside and the Crook, the canals and settlement fits; built on 7dcfa8a5f) and Crook/Ria (**K**, `freeze/crook-ria-1123`
bbe3c8506: `edit_520_crook.py`, `edit_521_farside.py`; built on 3c1a918b7). The owner's order: K takes the Crook and
Farside (x <= 335, 460 <= y <= 1110) whole; C takes every other cell it changed; the reshape stays wherever neither
reached it; C's Beacon knoll (its 523) is skipped (this line's restored knoll stands). Their scripts were written for
their own models (lake labels, pre-edit commits read from git), so their results are carried, not re-run:
- **Rasters**: in the zone, K's value wherever K or C changed a cell; elsewhere C's wherever C changed one, but the
  Beacon's box (845-863 x 1526-1548). C took about 110,000 height cells; 10,210 of its cells in the zone gave way to K's.
- **Records**: rivers by id, K's in the zone and C's outside it (C's and K's Crook rivers share ids 9111 on: K's);
  C's 14 new basins outside the zone (the East Abyss sumps, Soda Lake, the eight Alpine lakes) and its 5 replaced Iron
  Republic lakes removed, its 8 lake outlets and the Heartland palaeolake; K's five Crook calderas (`lf_crook_*`) and
  its Farside harbour (`tsunami_farside`).
- **Pins and regions** (one key, **5.1e24**, for all of them: Gemini's own pages used 5.1e20-5.1e23): C's 34 new pins
  outside the zone and K's 10 Crook towns; C's moves where it gives a reason (wet pins snapped dry, the Alps' owner-
  approved moves of Glaive and Stahlborn, the settlement fits; White Gills Hermitage to 1015,1430 as the owner moved it;
  Ardent snapped 22 km onto r024's valley bench by C's settlement fit, from the owner's 830,553: flagged); Yonni (was Yith)
  as K names it. Not taken: C's 12 pins in the zone (K's own Crook towns stand) and C's registrations of pins this line
  has (the Beacon, Misṭ-Gārḍan, Rēnbō-Phāl, the Devisers' camp); C's 'monastery' type mapped to a village (the Red
  Monastery of the Flashing Eye). C's regions (Zeijani, the Yusar enclaves, the Ria dynasties, the border carve-outs) and
  K's (Farside, crookshore, NWern Ocean, Shroudhills); the Eternal State's border is C's with K's Farside run spliced in.
- **Canals**: `edit_526_canals.py` (C's edit_523 step 2) traces the 22 canals again on this model: 18 on C's courses,
  four a little off (the Farside canal 81.7 to 72.8 km on K's Farside; Līng-Mā Lateral, Fossa Iziz, Canal Atton by a km
  or two). Their painted threads came with C's paint, so those four show C's lines.
- **Trade v5**: C's `gemini_trade_model.py` run on this model and its geology; its inputs are C's populations and road
  supplement with Shumar's Amaro entries kept, and the line's net51 (C left it alone).
- `tests/test_smodel.py` sections 23-25 are C's own checks.

**Malbari's Qol bridge** (the owner: "place bridge on map at open world step"): the model keeps no crossing records, so it
is recorded as the Qol ford is, a site in `openworld/SITES.json` (`sxanqolbridge01`, "The Qol bridge (Malbari)") on the Qol
Siṭrīm's own course (r272's point 823.57,1487.23, -423 m, dry, above its mouth; 3.2 km from Malbari), in the north shore's
sites with corridors from Phēr and to the Qol ford, so the region's road crosses there and core/world's bridge module
(42b) builds the span. It is drawn at the held region-cut pass; `xanadu-north-shore` must ask for bridges then
(`SITE_SPEC.bridges`).

**Step 3's fixes**, found by the tests and the bakes:
- Crook/Ria's 11 re-routed rivers (r002, r061, r078, r089, r113, r120, r130, r148, r175, r196, r234) kept their old courses'
  `bed_m` and `q_m3s` (145 points, 81 beds on r002: `geology.py` stops on them, on the Crook/Ria branch too): their beds
  rebuilt from the ground along the new course, held falling between their source and mouth, their flows stretched.
- Spider Lake, and the Double Delta / N Ria horsts (the reshape's pass 3 boxes 505-648 x 102-208, 645-828 x 185-288),
  lie on the ground continental-scope's Ria hydrology needs (9101 out of the lake; 9224 climbed 262 m over a horst):
  they take continental-scope's rasters whole, Spider with its rivers (9101, 9102, 9106, 9109) and without the reshape's
  crater, basin and outlet records. The Alph (r070), r613 and r753 keep the vale ring's courses over C's copies.
- The Crook and Farside zone takes Crook/Ria's rasters whole (4,124 height cells where the reshape's Crookshore bays and
  horsts still stood under K's rivers); the reshape's two bay landforms leave, and their check.
- Crook/Ria's own data, as on its branch: six of its rivers climbed over 50 m along their courses (9111 by 211 m near
  its mouth; 9113, 9123, 9129, r002, r130): 71 dry course cells carved down to each river's running low, temperatures
  lapsed and the paint relit; and 255 of its land cells held a hottest afternoon (th) under the warm month (tw): th
  raised to tw there.
- `kits/resources/data/lodes.json` takes continental-scope's three oil lodes (Locus, Yuni North, Shell), which its
  resource tests expect; the ledger excludes a pin whose stage is ruin as well as an uninhabited type (`46r`).

## 5.1 edit 27: `edit_527_lightwall.py` (2026-11-23): Lāiṭwāl's bay and wall

The owner chose "change the world" for Lāiṭwāl (`settlements/lightwall/PLAN.md` section 10, on claude/lightwall-ground
75121e0ed). At the model's 2 km cells, round the pin 1028,1653 (its own cell untouched: the town's bench, 1,430 m):
- **The bay**: the lake (1,315 m) brought up to the bench: 1027-1029 on row 1654 and 1026-1028 on row 1655 (joining it
  to the lake) flooded, 16-25 m deep; the shingle eased down either side.
- **The scarp**: the north boundary fault's face: row 1652 at px 1026-1030 raised to 2,650 m, the upthrown block rising
  about 6 % behind it (2,760 m, 2,880 m) into the existing range, fading over px 1024-1025 and 1031-1032. The open world's
  cut gathers the rise into a cliff (`extract_region.py`'s scarp layers come from the heights).
- The lake a cell south of the pin, the wall 1,220 m over it a cell north (`tests/test_smodel.py` section 26). The page's
  `lwPending` and `LW_PEND` come out after the region's re-cut (held with the others).

## Hook's spit (2026-11-24): three landform records, no raster changed

The owner chose "a spit at the pin" for Hook (`settlements/hook`; the Hook port session's note
`hook-map-edit-spit-2026-11-24.md`). Hook's pin `sm3ft5vrof` (809,923) was a wet cell 6 m under the Ring Sea on a drowned
flat; the continental records describe a peninsula and a spit (a carbonate shelf), which 2 km cells cannot hold. So it is
sub-cell: three `bench` records (core/world 41l) appended to `model/data/landforms.json` exactly as
`settlements/hook/world/landforms.json` has them, chained (41l stamps benches in order, so they union), each 5 m over the
sea (-1,495.2 m), batter 15 degrees:
- `lf_hook_spit` (809.025, 923.175; 4.7 by 1.9 km, east-west): the peninsula, its east end cut into the plateau's foot,
  its north shore the waterfront;
- `lf_hook_shank` (807.675, 923.75; 2.4 by 0.9 km, north-south): south off the west end, closing the lagoon;
- `lf_hook_barb` (808.0, 924.35; 1.2 by 0.5 km, turned -20 degrees): the tip curling back east-north-east.
About 10.6 km2 of fill at a mean 12 m. The pin stays at 809,923, on the spit 631 m south of the waterfront. No
`openworld/` region reaches Hook yet; a cut that does takes the three from here, and Hook's own `world/cut.py` already
skips a record the model has. 41l's `WLAND.check()` reports `toeOut` on each, since it reads each bench with the others off;
`settlements/hook/tests/test-hook-world.js` checks the chain's toe on a ring outside it instead (a 41l follow-up).
Checks: `tests/test_smodel.py` and `node settlements/hook/tests/test-hook-world.js` (15 pass). Rebuilt for the file's
bytes: the scale model's page, `settlements/lightwall`, `biomes/godshearth` (and its `prismbasin` station),
`openworld/xanadu-oidong-highrift` (`tools/reach.py`).

## The northern and north-western rivers in their local tongues (2026-11-24, Crook/Ria's c54909f2e re-run)

Crook/Ria's renaming (origin/crook-ria-kits-biomes-checks c54909f2e; its tools `smodel/river_names.py`,
`smodel/frozen_river_names.json` and `river-names-5.1.md` came onto the line with Integration 2's merge 5c8e4f3a2, its
model data did not) replayed on this model by river id, its names only, none of its geometry (`length_km`, `mouth_m`,
`source_m`, `to.at_px`, `kind` stay this model's):
- 44 rivers renamed, 25 more re-glossed or given a tongue: Low-Ria / High-Ria (9101 Rīwa-Wāta (Ria River), 9109
  Tlīla-Wāda), Külaneva (9103 Mere-Upe, 9104 Helme-Koski, 9107 Suur-Neva, 9108 Musta-Jõgi), Dzagh-Vardzi (9105
  Khōpri-Tskhali (Crook River), 9110, 9124, 9125, 9133), and 33 northern Farside courses (Y <= 515) in Yonni-Zāg
  (-Dānu, -Vēli, -Khōra). 9103 and 9104 had continental-scope's subtitles here ("North Delta River", "North Headland
  Fork"), not the branch parent's: the branch's names replace them whole.
- Every `to` naming a renamed river (49), seven tributaries' glosses naming their trunk by its old name, the note of
  `lf_crook_cascade_caldera`, and the notes of settlements `sdv8flumibridzi` and `shk2kaskedi` (found by id: their
  reconcile key here is not the branch's).
- Checked: the tool, run on this model in memory (as `tests/test_smodel.py` section 7 runs it), names all 44 as here.
  It would also re-coin continental-scope's eleven Hajlandsk Alps rivers and the Locus delta and give 9102 the Hām
  tongue: not this renaming's, left as they are. `tests/test_smodel.py` 396 pass.
- Re-baked where the names reach: the pages that read `rivers.json` (`tools/reach.py`: Blakhed, Strongwall, Tempest,
  Thalaba, Labyrinth, Godshearth), and by name only, by id, the three files with no generator here: `biomes/wouterwall`'s
  region cut (9105, 9110; page rebuilt), `openworld/resources-settlements.json` (r074) and the globe's
  `gallery/krator-globe/globe_data.json` (38; not republished).

## 5.1 edits 28 to 33 (2026-11-24 and 2026-11-25): the owner's map pass

The edits run in this order on b6b57c130 (the page fix): 28a, 28, 28b, 29, 30, 31, 32, 33, 34, 35, 36 (followed by `edit_528_ria_sound.py` on the coastal Ria Sound mouth, below). Each refuses to run twice;
to change one, check `tools/scale-model/model` out at b6b57c130 and run the chain again. Each writes a
`<script>.report.json` beside it.
- **28a, `edit_528a_dome_shield.py`: the Dome as the shield volcano its record describes** (the owner: "im not sure the
  Dome biome got rendered on map correctly"; the polygon held uneven upland). A convex shield round the polygon's
  centre (1351,146; ~100 km across) replaces the upland:
  - It rises 1,450 m over the highland round it, its foot read by bearing 3-10 px outside, from ~2.2 km to a 3.6 km
    summit. A first cut set it 1,440-2,925 m, under that highland ("it should stand out / rise immediately").
  - A ~220 m step of lava-flow fronts stands at its edge.
  - An 8 km summit caldera, 160 m deep.
  - Radial lava ribbing, a quarter of the land's fine texture.
  It never cuts the land past the polygon, and keeps the shores only where it moved the land. It runs before 28, so the
  Ria's headwaters route off it (Cfa).
- **28, `edit_528_ria_network.py`: the Ria basin as one river system** (the owner wanted "an extended
  mississippi/missouri system" instead of squiggles, laid in valleys that respect continental-scope's Ria country). The
  basin's 30 rivers (9107, 9103 and 9104 aside) are re-routed by least cost over the land. The waypoints are their towns,
  canal ends and old courses. Every laid course absorbs the next, so a river joins the first river it meets and none
  cross. On the Dome's shield, old-course guide points are dropped. A river rising on the shield (9204 Dōma-Nōrta,
  9205 Dōma-Sūtha) rises halfway up the flank facing where it goes, so it runs down off the volcano rather than over it.
  9102 Hām-Tsēk keeps the Web-Cleaver Gorge cut for it ("ham tsek river fell out of the canyon carved for it"):
  - where its old course runs over 300 m under the land round it for 8 points or more, that stretch is locked;
  - its ends are fixed, and the stretch is spliced back as it was, unmeandered (`GORGE_RIVERS`).
  The courses
  are smoothed, then given a two-scale meander (retried flatter where it would cross). The channels
  and floors are cut, walls capped at 250/120 m. The old courses' grooves are filled where no new course runs. The beds
  and the ground along every course run downhill. Flow is re-accumulated, and each `to` names the river joined.
- **28b, `edit_528b_ria_threads.py`: the old courses' painted threads** painted out of the satellite and relief (within
  12 px of an old basin course, over 2 px from any new one).
- **29, `edit_529_arch_reaches.py`: the Arch's graben river in reaches** (the owner: "one river that feeds into multiple
  lakes"). The one-cell water line over the lakes became dry ground. Vai Ahi (islanderw tongue, `r_arch_1`-`7`) rises on
  the mainland past the north-east lake and runs lake to lake to the sea.
- **30, `edit_530_white_pass.py`: White Pass, White Lake, Matron's Coast, Arkerum** (the owner's polygons and pin,
  `edit_530_live.json`):
  - Matron's Coast is raised from the sea (32,012 km2), Cfb rainforest. It slopes from its high points to the new
    shore: a harmonic surface between the hills round it and the sea, flattened toward the sea, hills growing with the
    height. The old coastal strip within 8 px is graded into it (only raised). Then it is weathered ("apply realistic
    weathering"): 24 rounds of stream-power erosion, each filling the depressions (priority flood), draining every cell
    to its steepest neighbour, and cutting by K x area^0.5 x slope. Slope creep (diffusion) follows each round, so the
    valleys branch down the slope and the ridges between them round off. 23 rivers run on across it, their channels cut
    to the running low.
  - Arkerum's ejecta crater is the Spear-Queens' city: floor 400 m under the plain round it, rim 300 m over it, and a
    breach valley falling to the sea.
  - White Pass is a U-trough over a 5,400 m summit.
  - White Lake is a natural glacial lake, with the Yeti town of Whitelake on its shore, which tolls the pass ("make white
    lake a more natural mountain lake landform"). Its trough follows its own low ground, winding, its width breathing.
    Its floor is overdeepened in the middle, held by a moraine lip at the outlet end, and lumpy with till. The lake (WH)
    is the water the basin holds, so its shore follows the floor.
  - The cut cells get the nearby land's air and classes (edit 32's helpers, below).
- **31, `edit_531_mistheights.py`: Mistheights** (polygon `edit_531_live.json`). The cut through the W outer wall:
  - Two entry valleys funnel warm damp north-westerly air up to 3,900 m.
  - A misty high country runs at 3,900-4,300 m: Cfc under 4,800 m, 3,500 mm.
  - The way out west is easy (3,000 m). The way east crosses a 5,400 m col, as hard as White Pass.
  - Its edge is ragged like the Silent Vale's ("more irregularly bordered"). Each valley is routed through its waypoints
    over the land's own low ground and cut winding (edit 32's `route`, `valley`). Short side coves and hanging valleys
    (3-7 px, their heads 300-900 m over the floor) branch off every ~6 px on alternating sides.
- **32, `edit_532_sw_wall_trigemini.py`: the SW outer wall and the Trigemini Pass** (the owner: "a few small vales to
  break up the complete airlessness, but most prominently ... the Trigemini Pass region which contains a Cold Lake type
  lake at its center and provides one of Dalab's backup routes to the Rift"; polygons `edit_532_live.json`):
  - Three U-troughs meet at a basin round 279,1120. Its half-frozen tarn is like Cold Lake: level 5,680 m, WH.
  - Each trough is routed, not ruled (`route`, `valley`): least cost over the land (height-weighted, with a smooth noise,
    kept to the polygon). It is smoothed into a winding course whose col stands at its own saddle. The width breathes
    0.7-1.3x, and the walls rise unevenly. The vales are routed the same way.
  - NE over a 6,350 m col to Dalab's side (4,870 m).
  - S over a 6,250 m col to the w rift highland (4,630 m): Dalab's back way to the Rift.
  - W over a 6,450 m col to the copper glacier's head (5,130 m).
  - Three vales cut into the crest (heads at 410,1213, 568,1292 and 628,1362; 5.9-6.2 km), each opening onto the
    breathable flank nearest it.
  - SW outer wall (biome) and Trigemini Pass become default regions, key 5.1e28.
- **33, `edit_533_ricochet_craters.py`: Ricochet Peaks' ejecta craters** (the owner: "a few ejecta craters leading to a
  few semi-habitable pockets"):
  - Four craters sunk into the 9-15 km peaks: West 1215,1535 (5,400 m), North 1295,1515 (5,800 m), South 1335,1592
    (5,600 m) and East 1450,1558 (5,300 m). Each is 28-32 km across, with a 250 m ejecta rim and an apron.
  - Winding cols (6.3-7 km, routed as in 32) chain them with the old 6.9 km ice-tarn crater at 1375,1525. The chain runs
    from the southern flank by Longsong to the southern flank by the High Rift.
  - The pockets are dry tundra and ice (ET/EF): the range gets ~75 mm.
  - The East crater is the semi-habitable one, a hydrothermal field ("cryofumarole type ecology"). The impact fractured
    the crust, and the High Rift's heat drives water through it, as at Haughton:
    - six fumaroles (`vents.json`, kind `fumarole`, steam on the page), their steam freezing into ice towers;
    - a hot-spring pool at 5,292 m;
    - warm ground up to +13 C, the warm ring round the vents Dfc (moss, microbial mats, scrub), the rest ET, ~380 mm of
      fog-drip.
  - Ricochet Peaks becomes a default biome region, key 5.1e29.

- **34, `edit_534_half_dome.py`: the half-dome shield** (the owner asked whether a shield forming at the edge of the
  Tharn Uplands' continental rock would be a "half dome" since lava cannot run uphill, and chose site A, the west face).
  It is the analogue of Kīlauea against Mauna Loa, or Etna against the Peloritani. The vent is at the scarp's foot
  (1520,128):
  - the shield falls from a ~6.4 km summit to its foot over a 240 km reach (twice the first cut's, "make the new
    volcano twice as wide"), its west foot meeting the Dome's;
  - the land takes the higher of the two, so the shield only adds; westward it spreads the full reach, and eastward it
    buries the scarp's lower ramp and meets the rising upland ~50 km in;
  - a rift zone runs along the scarp as a wandering, broken chain of cones, and a 12 km summit caldera holds a lava
    vent (`vents.json`);
  - on the free west flank, a landslide amphitheatre (~540 m deep, like Etna's Valle del Bove): rounded head upslope,
    ragged sides widening downslope, open to the toe; and its hummocky debris apron;
  - young lava is painted basalt-dark toward the summit;
  - region "the half-dome (to be named)", biome, key 5.1e30.
  It runs after 33 (no river crosses it).
- **35, `edit_535_veiled_mountains.py`: the Veiled Mountains, Matron's Coast's islands, the north-west's climate audit**
  (2026-11-26; polygons `edit_535_live.json`). It runs after 34.
  - **The Veiled Mountains** become one highland biome, the homeland of another of the Hayrants' cousins. Regions 174
    and 175 are cut as U-valleys that follow their polygons: each floor rises from its mouth toward the tsunami coast up
    its own fingers, walls rising ~1,400 m to the edge. The floors (2,600-3,050 m, the Veilpass's lowered alike) are
    set in the band where the land round them is cool temperate by height alone: warm month under 22 C above
    ~2,400 m, cold month over -3 C below ~3,150 m. The rest of the polygon is megabreccia
    mountains: up to ~2.6 km above the nearest valley floor, in blocks (Voronoi cells ~6 px, 12 km across) each offset
    and tilted, their edges softened as talus. They are faded into the land round the polygon over ~12 px along a
    ragged line. The Veilpass (was Mistheights) keeps its valleys. The valley floors are megabreccia too, worn down
    (the same blocks, a quarter of their relief, softened). The whole highland is then weathered with edit 30's
    `weather`: 20 rounds of stream power and creep, draining out of the polygon.
  - **The valleys' climate** is not forced: temperatures from their height, rain and classes from the winds (edit 36).
  - **Matron's Coast's temperatures** came from the old sea's raster values (a -22 C cold month under Cfb). Its plain
    (under 1,800 m) now takes them from the nearest coastal land of the same height outside the polygon; the old
    highlands inside it keep theirs. That land is hot (a ~29 C warm month), so the coast is hot and humid, and the
    temperate rainforest stands higher up the slopes where the height cools it ("no cool current and the rainforest is
    just higher up the slopes"). The classes come from edit 36's winds.
  - **Matron's Coast's fringe of islands:** the coast within 8 px of the open sea (away from Arkerum and every pin) is
    drowned where a two-scale noise falls under a threshold rising toward the sea. Rivers that crossed it end at the
    first water.
  - **The north-west's audit** (`x < 700, y < 1000`):
    - the straight temperature seams of old stamps (the worst down column 271) are smoothed: the local fit on height
      plus the smoothed residual, within 6 px;
    - the rain seams and lone spikes take the 7 px median;
    - land under 6,800 m still classed airless takes the air of the land round it;
    - only the plain contradictions are re-lettered, the model's own subtype thresholds left alone. These are A where
      the cold month is under 18 C; EF with a warm month over 0 C; ET whose warm month reaches 10 C; C with a cold
      month under -3 C, or D with one over 0 C; and C or D with a warm month under 10 C.

- **36, `edit_536_wind_climate.py`: the rain and climate of the north-west, the Ria and the Crook from the winds**
  ("let the rain and climate in the northwestern lands fall out natural from prevailing winds, evaporation, and
  elevation/rain shadow effect"; "do similarly for ria and crook"). A moisture budget is carried by five winds, each a
  pass downwind cell by cell, their rain summed by weight: north-westerlies 0.40, westerlies 0.20 and northerlies 0.15
  off the ocean; south-westerlies 0.15 and southerlies 0.10 off the interior seas.
  - Water evaporates toward 85 % of saturation at its temperature.
  - Over land the air holds 95 % of saturation at the cell's mean temperature (its height); half the excess rains out
    (orographic rain), 0.8 % of the rest falls anyway, and the land gives 70 % back.
  - The lee of a ridge stays dry while the air descends and warms: the rain shadow. The air mixes sideways (3 px), so it
    works round the crater walls.
  - The pattern is calibrated as a P^0.5 to the region's median rain, at most 4,000 mm.
  - Then every A-E class in the region follows from its rain and temperatures (Köppen; the season letter kept, B at
    20 tm + 140 mm); the hyperalpine, airless and water classes are left.
  - The region is x < 700, y < 1000, plus the Ria (x 480-1460, y < 330) and the Crook (x < 280, y 540-1290), faded
    over 30 px into the rest of the map. Tuning: `W36_*` environment variables.

Cuts into an airless crest (30-33): a cut cell keeps its -90 C airless temperatures through a lapse and its class O
through the reclimate. So the cells moved under 7.2 km take the temperatures of the nearby land of their new height.
Every moved land cell gets the hottest afternoon over its warm month and the coldest night under its cold one. The O
class is let go, so the reclimate classes the cell from its climate. Biome kits for Matron's Coast, Mistheights, the
SW outer wall and Ricochet Peaks are a follow-up.

## 5.1 coastal reshape: `edit_528_ria_sound.py` (2026-11-24): Ria Sound's dendritic ria and East Bluff

The owner flagged Ria Sound's synthetic axis-aligned bay (`615..624 x 140..142` at -14 m + 1-px +78 m spike at 626,140 from
continental-scope's settlement fit, separated by a 44 km +6 m plug from the -49 m eastern box `648..671 x 133..141` sliced at
Step 3's `x <= 648` paste seam) and approved reshaping `px 598..677 x 123..160` into a continuous 70 km S-curving drowned
dendritic ria with East Bluff as the southernmost assimilated Kuruneva town (`settlements/floating-city/PLAN.md` section 8):
- **The sound**: S-bend rock-jawed tidal narrows at `622,141` (-38 m) opening into **the Floating City's** sheltered central
  bay at `635,138` (-49 m), 4-connected to the NW Ocean (`w_lbl4 == 1`) and branching into three drowned river-mouth arms;
- **The three rivers & canal**: `9101` *Rīwa-Wāta*, `9107` *Suur-Neva* and `9108` *Musta-Jõgi* each descend with 0.0 m climb
  into open sea water at 0 m (`to: {sea: 'ocean'}`); `cn_ria_tongqu` locks directly into *Musta-Jõgi* Cove (`649,130`);
- **East Bluff (`sriasound1` moved to `649,141`, `5.1e35`)**: +82 m tsunami-safe promontory dividing the *Rīwa-Wāta* and
  *Suur-Neva* arms, 1 cell south of -28 m harbor water, inside `r27arcflow1` (*Arcflow Republics* / Kulanewa Free-Towns) as
  *Suudme-Kuluuna* (`tests/test_smodel.py` section 27).

## 5.1 edit 39 (2026-11-29): the owner's lore, the Hām-Tsēk past Silkbranch, Region 177's valleys

Key `5.1e39`. `tests/test_smodel.py` sections 29-31.
- **39, the records** (`edit_539_lore_records.py`, from `edit_539_live.json`, the live map read on 2026-11-29):
  - 27 new pins with the owner's lore in their notes: Torque (the graveyard of dynasties, a no-man's land on the White
    Pass trade), Noviziz, Jamrock, Hub 02 with Hush House and the Ancient Mines (the Line's tunnels), the Society of the
    Needle's North, East and West Citadels (no South Citadel pin yet), Arc Head, Aku, Broadknuckle, Irongate, Monomer and
    Dimer (Leng's notes too: the three tunnel-linked arcologies; the Spear-Queens come from Dimer), Lake Reavers,
    Silkbranch, Redbranch, Ruby Hill, Dido, Bulkhead, Farcliff, Sorrow Fork, Lament Fork, the Purified Zone, the
    Perimeter and Siren's Hall.
  - 15 regions: Arc Head Rep., Mo-Veche Rep. (the owner's "Mo Veche Rep,." tidied), the Skeleton, Aku, Glorious and Tide
    Ikkis, the Hill People, the Arch Tribes, the Fleetborn's ports of call, Region 177, and five the owner redrew under new
    ids: the Veiled Mountains, the silent vale, the Realm of Dalab, the Lower Ria Dynasty and Jimjam. Their old ids
    (`rmwx28eysqk2e`, `rmw4wizrk66e1`, `rmw5ruqmv60t3`, `r27lowria01`, `rmv9g32xg2gqt`) are retired: the regMerged block
    deletes them. Documents and biome kits elsewhere in the repo still name the old ids.
  - Renames: `r27yonnishr` is the Spear-Queens; `rmwetizlzivnz` is the Shrouded Hills; Yonni is a town; `sriasound1` is
    the Floating City, an inhabited ruin, at East Bluff (649,141; the live map held a stale 626,140); Mo-Veche's pin takes
    the Mo-Veche Rep.
- **39b, Region 177** (`edit_539b_region177_valleys.py`): eight branch valleys off edit 37's chain of tarns. Five run east
  to cols on the region's east edge (floors 2,950-4,900 m, walls ~1-1.5 km at the col); three run west into the crest as
  troughs ending in cirques. The floors are worn megabreccia as in the Veiled Mountains, and the valleys are weathered.
  The climate is not forced: the floors come out boreal (Dfb/Dfc) low and tundra (ET) high.
- **39c, the Hām-Tsēk** (`edit_539c_ham_tsek.py`): from the Web-Cleaver Gorge's elbow (1155,279) the river now runs the
  gorge already carved south of its old course. It passes about 26 km north of the Korona village at 1063,345, comes out
  onto the plain, and passes Silkbranch (912,189) into the Rīwa-Wāta. No valley was laid: only the channel was kept
  downhill (a ~200 m sill at the elbow, ~15 m elsewhere). The old lower course is Kōmpa-Ēsta (9220): a smaller river
  (~350 m3/s) through Lodestone to the old junction by Siren's Hall, with the tributaries 9218, 9219 and 9221. The
  Ria's flow below both junctions is rebalanced.

## 5.1 edit 40 (2026-11-29): Eidolon and Arcbeam

`edit_540_eidolon_arcbeam.py`, records only, key `5.1e40`, `tests/test_smodel.py` section 32. Two decisions of
2026-11-25 had not reached the map. `skz25tuq0w` at 1016,1058 is renamed **Eidolon** (`settlements/eidolon/PLAN.md`:
the refurbished Arckibuz and its walled town). Its census stays the Bowl's 10,000 + 6,000 (`core/region/data/
bowl-tune.js`, no longer `tbd`); the plan's ~7,860 is the older figure. **Arcbeam** gets a new pin, `sarcbeam1120`, at
its gorge in the arachnoid canyons, px 1120,190 (`openworld/catch-bowl/PLAN-SITES.md` 7c; its carve and road are still
to do). `openworld/SITES.json` names the site Eidolon.

## 5.1 edit 41 (2026-11-29): Esper beside its river

`edit_541_esper.py`, records only, key `5.1e41`, `tests/test_smodel.py` section 33. `sq11desertw7` (**Esper**) moves
from 1042,1083 (895 m, 231 m above the Bruk cedra 10 km off) to **1037,1085**: 763 m, 15 m above the river's bed and 2
km from it, 16 km2 draining through the cell where the old pin had a 164 km2 wadi within 3 km, 68 km from Eidolon. The
owner, 2026-11-29: "we can move esper by its river". The survey is `openworld/catch-bowl/PLAN-BLUEPRINTS.md` section 8
(`openworld/catch-bowl/tools/site_survey.py`). `core/region/data/bowl-tune.js` moves the place with it.

## 5.1 edit 42 (2026-11-29): seven cold nights, the page budget, a stale test

- `edit_542_cold_nights.py` (raster only): 7 crater-floor cells from edit 37 (Ricochet Peaks, x 1132-1133 and 1462-1470,
  y 1542-1558) had their coldest night `tl` at the -89 C airless floor under a -17 to -25 C cold month. Each now takes
  the cold-night offset of its valid neighbours (tl -28 to -37 C). test_smodel's "th and tl on every land cell" check
  passes.
- `model/BUDGETS.json`: the single `scale-model.html` (21.3 MB) is the model's working copy, which every tool loads.
  Its cap is 24 MB. The published page is `build.py --split`, every file under 16 MB.
- test_smodel's SE Tharn check follows edit 37, which retuned that crater as the Old Ice-Bowl (floor 5,100 m; it was
  the 6,910 m tarn).

## 5.1 edit 44 (2026-12-01): the Oidong Valley's lower walls, foothills and rain, from the Godot-native valley

`edit_544_oidong_valley.py` (raster, with the valley's notes on key `5.1e43`), `tests/test_smodel.py` section 34. The
owner, 2026-12-01, on the Godot-native valley (`godot/oidong.tscn`, `openworld/oidong-highrift/tools/valley_land.py`):
"a combination of a high walled rift valley and a himalayan valley ... walled off from the world by the tall mountains
on each side"; and, asked whether the model should take the matching land so the region's plan can take the villages'
accepted sites: "yes, edit".

- **What moved.** 15,716 land cells, every one inside the Oidong Valley's polygon; none outside it, no water cell. The
  mean lift is 905 m (95 % under 1,821 m, the most 2,597 m); 16 cells fell (97 m at most, the water's cuts). The
  walls 6-10 km from the river stood a median 530 m over the floor and now stand 1,879 m; 14-18 km out, 842 m and now
  2,138 m. The floor, the lakes, the river's bed and the polygon's edge are as they were (the edge within 108 m).
- **How.** The Godot valley's land (`godot/data/oidong-valley/region/height.f32`, 500 m a sample) is averaged over each
  model cell. That land measures its walls against rims 40-70 km back, in the Ricochet Peaks and on the north rim: taken
  whole it would lift the craters edit 37 tuned by 1-5 km. So a cell takes a share of the Godot land's departure,
  `(1 - a / R_local) / (1 - a / R_godot)` (a: the model's height over the valley's floor; R_local: the model's height
  over the floor where the polygon's edge crosses that wall): all of it at the floor (the foothills, the fault benches
  and the lower walls are the Godot valley's), none at the polygon's edge. For the walls' own term this is the same
  early-rise profile (a point at a fraction f of its rim's height stands at 1 - (1 - f)^2 of it) drawn to the local rim.
  In sum the model takes about half of the Godot valley's departure inside the polygon.
- **What it leaves.** The Ricochet Peaks and their craters, the north rim, the High Rift (the Godot valley takes only
  the water's work there, under the model's cells), and everything within 8 km of the Cataract's lip: Strongbow hangs in
  that scarp, and the web region cuts its own fall there. The Godot valley's far land is therefore still higher than
  the model's beyond the polygon; `openworld/oidong-highrift/KNOWN_ISSUES.md` says so. Asked whether the model should
  take that land too, the owner said "Leave the craters" (2026-12-01): it stays as it is.
- **The rain and the classes.** The polygon's median rain was 188 mm (BSk, Dsc and ET on the walls). It now has a
  walled valley's rain, the Godot valley's own: 700-1,200 mm on the floor, a cloud belt of up to +900 mm centred
  1,300 m over it, drying above 3.5 km (median 1,004 mm; the floor 737 mm before, 1,365 mm now), eased in over 8 km
  from the polygon's edge. The classes follow from the lapsed temperatures and the new rain (edit 37's rule): Cfb 2,317
  cells, Dfc 1,391, Dfb 934, Cfa 423 on the floor and the lower walls; ET 6,428 and EF 4,618 above them (the walls stand
  higher and colder than they did).
- **Kept consistent.** Temperatures lapsed; the paint relit and tinted, the floor's meadow and the walls' forest belt
  painted in; 14 river courses over moved ground kept running downhill (no course re-routed, no `bed_m` rewritten: the
  floor did not move). No pin moves.
- **The Godot valley's tools read the model too**, and from the edited model would draw the walls in twice. The model's
  rasters over the valley as they stood before this edit are kept in
  `godot/data/oidong-valley/region/model_base.npz` (h, wl, p, tm, tc, tw over px 924-1712 x 1462-1723, and the rivers
  that cross it); `valley_land.py` reads its base from that file (`VALLEY_LIVE_MODEL=1` reads the live model instead).
  After the edit `bake_valley.py --check` still reads fresh for all three stations. The script writes the file only if
  it is not there; on a re-run on another line, keep the committed one.
- **Owed downstream:** the open-world region's re-cut (`openworld/oidong-highrift`: its land, its relief, the ring of
  Longsong's villages at the accepted sites, the sim's year test), `xanadu-oidong-highrift`'s cut where it shares the
  valley, the geology and resource re-bakes (`geology.py --cell 4`, `--lodes`), `godot/tools/sync_core.py`, and the page's
  republish. The Longsong station's own bake does not change.
## 5.1 edit 43 (2026-11-30): the eastern highlands' peoples (key 5.1e42)

The owner approved these on 2026-11-30 in the Tiguantin session (`biomes/ehighlands/PLAN-PLATEAU.md` section 6,
`kits/guari/PLAN.md`, `kits/hill-talei/PLAN.md`, on `claude/tiguantin-ehighlands`). `edit_543_ehighlands.py` changes
records only, no raster. Every name except Guari and the town names from `core/simulation/PROPOSAL-GUARI-TALOVOLCI.md` is
still a proposal the owner may change.
- **Tiguantin Viejo** (`sguariviejo1`, town, ~1,200 people) is pinned in the cloud forest at 1093,860: 2,682 m, Cfa,
  4,000 mm. The owner said "Move viejo to cloud forest". Its old spot, 1138,858, reads 4,616 m ET, which did not match
  the cloud-forest station built for it.
- **`tube_lesser_06`** now runs from the Lesser Throne's vent (1130,854) over the western rim and down the wet face to
  Viejo: 8 points, ~77 km (it used to run 38 km east to 1151,865). It is 15 x 10 m as before. The rim at ~1105,860
  stands about 270 m above the trough inside it, so the tube lies about 330 m deep there. `cav_monks_archive` moves to
  Viejo, with a 16 m skylight.
- **Pins** (`SETT_ADDED 5.1e42`):
  - The Guari towns Qoripata, Umapampa, Kallpamarca and Chakipunku.
  - The Apu's white-clay pits (outpost) on the old Viejo spot, ~4,430 m: kaolin from the Throne's altered tuff.
  - The Apu's high shrine (outpost) on the 6,552 m summit at 1119,735.
  - The Hill Talei's places, named by their tongue's drift rules (`tools/names/talei.py` on the Tiguantin branch;
    they call themselves the Ausari, and "Hill Talei" is the Izani name, kept for the region):
    - Airuna, "the iron", their town.
    - Three market villages: Samarfera (the summer fair), Nurzkeita (the north gate) and Uintarfera (the winter fair).
    - Furtxa, "the forge", the iron works (village).
    - Tumak, "the tombs", a necropolis (ruin).
  - There is no works, shrine or necropolis pin type, so these take the nearest existing one. Kaolin is not a
    `kits/resources` node kind either.
- `s5p5j083tj` is named **Guari**, a town of ~8,400 (`SETT_MOVED 5.1e42`).
- **The Hill Talei region** (`rhilltalei01`, political, `regMerged 5.1e42`) is traced from the ground. It takes the e
  highlands' cells over 1,500 m that lie south of a ragged line at y ~941, east of a ragged line at x ~1021, and outside
  Tiguantin. That comes to 36 points and ~26,500 km². Its east and south edges follow the e highlands polygon. Eidolon,
  Talia, Esper and Guari stay outside it.
- test_smodel section 34 checks all of the above.
- Owed downstream:
  - The station builds that read the tube (`biomes/ehighlands` station 3, station 7 and `shared/45t-host-tube.js`, and
    `biomes/nhighlands/stations/tiguantin`) belong to the Tiguantin session.
  - `openworld/pinnacle/data/region.json` names `tube_lesser_06`, so it needs a re-cut on the integration line.
  - The geology, lodes and resource-ledger re-bakes that follow a pin change (see the queue's notes) also run there.

## 5.1 edit 45 (2026-12-01): the Rim Post's volcano restored, the lake kept

The Beacon's Rim Post stands on the middle Erewhon volcano's summit, 17 km north-north-east of the lamp. It was placed
on the model as it stood on 2026-11-16 (`d1c7d6682`), and `settlements/beacon/ground/knoll-patch.json` holds those 295
cells. The 11-23 re-run (`9debd70f7`) carried `edit_517_vale_ring.py`, which pressed the lake's south shore and rim
north, and the volcano went with them. Its summit ended up at about 856,1524 on the new south rim, only 101 of the 295
cells still matched, and Beacon's verify failed `rimpost-placed`. (Edit 44, the Oidong Valley's, was made on godot-unity and put back after this one when godot-unity merged into main.)

The owner said "restore volcano". Asked how, they chose to put the volcano back and keep the lake's new, thinner
shoreline. `edit_545_rim_volcano.py` changes rasters only:
- The patch's 295 cells are written back byte for byte. That left the summit pitted: the patch holds only the cells
  `d1c7d6682` changed, not the three summit cells inside its oval. Edit 45b, below, puts those back, so the summit is
  856,1532 at 1,579 m. (An earlier version of this section gave 855,1530 at 1,505 m, the highest cell the patch holds.)
- The moved summit is the ground over 900 m joined to 856,1524, outside the patch, plus one cell of land round it: 83
  cells, up to 1,577 m. It is filled as a membrane between the shore and the restored knoll, with ±35 m of seeded
  relief, and now rises from the water to 500-650 m at the volcano's north foot.
- Water, the lake's level and every record are untouched. The rasters follow through edit 32's `finish`: lapse, rain,
  class, zone, paint and relight.
- test_smodel section 35 checks it. The edit sets the model key `edit_545`. While that key is set, edit 17's lake check
  reads the middle volcano at its restored summit, not at the vale ring's warped spot. After 45b that is 856,1532,
  checked against 10-24 cells back from the shore.
- Owed downstream: Beacon's `knoll-patch.json` overlay is now a no-op. Re-cut whatever reads this ground: Beacon's far
  land, `openworld/xanadu-north-shore` and `openworld/xanadu-oidong-highrift`.

## 5.1 edit 45b (2026-12-01): the Rim Post volcano's summit cells

Integration 2 found that Beacon's verify still failed after edit 45: `rimpost-placed` read a base of 1,297 m against
the layout's 1,578 m, and the sight line ran 136 m under the ground. The patch holds the 295 cells `d1c7d6682` changed,
not the three summit cells inside its oval that it left alone, so edit 45 left a pit on the summit.
`edit_545b_rim_summit.py` writes those three cells back to their 11-16 bytes:

| cell | 11-16 | before 45b |
|---|---|---|
| 856,1532 (the Rim Post) | 1,579 m | 1,296 m |
| 856,1531 | 1,567 m | 1,316 m |
| 855,1532 | 1,468 m | 1,091 m |

- The rasters follow through edit 32's `finish`.
- Of the 11-16 volcano's 154 cells over 600 m, no other still differs. The ring round the patch does differ: that is the
  vale ring's lake shore, which the owner kept.
- The model key `edit_545b` marks the edit. test_smodel section 35 checks the three cells and the summit, and the lake
  check reads the volcano at 856,1532.

## Repair (2026-12-03): edit 44 and the South Rim benches back after the godot-unity merge

The merge of `origin/godot-unity` into main (`2d5c038d0`, on `claude/merge-godot-unity`) took integration-4's side for
every raster but `z.png`, and for the one-line `defRegs` and `defSetts`. It kept edits 45/45b and lost edit 44 (the Oidong
Valley) and the South Rim benches (`bf0ddb260`, its author's "edit 45", key 5.1e45: three benches, Kraghoul and the five
Warden towns). `3adc14964` merges them back cell by cell and record by record; no cell or record was changed by both
sides except Guari's notes, which keep integration-4's. The benches' model key is now `edit_545_benches`, since edit 45
holds `edit_545`. Lesson: a binary or one-line file in a merge takes one side whole; check every raster against both
parents (`git rev-parse <rev>:<path>` per side) after any merge that crosses a model edit.

The same day `9b41675ba` (the merge line, before this repair reached it) had re-run both edits on main's model instead,
the queue's usual way, naming the benches edit 46. The two results agree: 83 height cells differ by one raw unit (about
0.3 m, rounding), every other raster cell for cell. The line takes this repair's rasters and names (`edit_545_benches`),
and keeps that commit's re-bakes (geology, lodes, the ledger) and test_smodel's benches checks (section 39).

## 5.1 edit 46 (2026-12-03): Mount Abora, the long isle's island cone (key 5.1e46)

The owner, 2026-12-03 (D11a of `openworld/xanadu-sphere/handoffs/00-MASTER.md`): Mount Abora moves in to about 15-19 km
north of Erehwon on the Sultan's Boulevard axis, behind the Pleasure Dome's isle from the Lake Gate quays, an Atitlan-style
cone about 3,000 m over the lake. That spot is Grēṭ-Āil, the long isle, and the owner chose "Do A": the isle becomes
Abora's island cone, with the Azure Dream's cove on its south flank and Grēṭ-Āil's seats kept.

Abora had never been on the model. It stood only in `settlements/xanadu/tools/bake_erehwon_station.py`'s `CONES`, on the
north shore 34.5 km out; that copy is dropped, and the station bake follows the model.

`edit_546_abora.py`:
- Centre: Antigravity's point (-1,500, -19,000) in Erehwon's station frame, px **840.25,1498.4**, 19.1 km from the pin,
  4.5 degrees west of north.
- Profile: ground = max(model, -520 + 3,000 (1 - r/R)^2.15) inside R = 8.5 km, the station bake's cone, so it only
  raises. The summit cell 840,1498 takes the full rise: **2,480 m**.
- 43 cells raised, 23 of them lake cells that turn dry. The isle grows from 88 to 111 cells (x 834-856, y 1495-1503).
- The cone's foot stops short of every Azure Dream seat: the cove head 845.075,1502.493 (12.7 km), the summit station
  844.545,1499.98 (9.2 km), the west-end village (11.1 km), the north-shore and east-end villages. The script refuses
  to run if any of them would move.
- The rasters follow through edit 32's `finish`. A landform record `lf_abora` (kind `stratovolcano`) carries the cone's
  centre, radius and crest for the bakes.
- test_smodel section 36 checks the summit, the distance and the seats' ground.
- Owed downstream: re-cut `openworld/xanadu-lake-shore`, `xanadu-north-shore`, `xanadu-oidong-highrift` and
  `settlements/azure-dream`'s region; then the Erehwon station bake (`godot/data/erehwon-vale`) and any sight line that
  crosses the isle westward (the Azure Dream summit station's lamp, Erehwon's views, Phēr's).

## 5.1 edit 47 (2026-12-03, records only, key 5.1e47): Grēṭ-Āil's pin; the west watch fort in the Sultanate

Asked by the Xanadu sphere master after the D8 pin check (the owner: the model's pins win). `edit_547_records.py`:
- **Grēṭ-Āil** (`sgretail0001`, village, Xanadu Sultanate) is pinned at its seat, the Azure Dream's cove head on the
  long isle's south shore, **845.075,1502.493** (the `isle` site's origin in `settlements/azure-dream`). Before this the
  model had no pin for it, and the docs carried the 11-16 isle's spots.
- **The west watch fort** (`smarchw0001`, 818,1531) stood 2.2 km outside the Xanadu Sultanate polygon. The polygon
  (`rmufcgvtxatfx`) takes one vertex, 818,1535, on its edge 760,1508 -> 837,1537. The fort is now inside, and Tuatara
  (818,1554) stays outside. The fort also joins `openworld/SITES.json`'s `xanadu-lake-shore` sites, with a corridor from
  Erehwon, so the next cut of that region lays its road.
- `gemini_trade_model.py`'s caravan N6 now ends at Erehwon's pin 841,1507.9 (65 km) instead of 805,1516.
- The south watch fort (843,1546) also stands outside the polygon. It was not asked about and is left as it is.
- Also fixed: `51-region-store.js` didn't parse after the repair (the edit 44 block lacked its `localSave(); }`, as
  godot-unity's own copy does). test_smodel section 37.

## 5.1 edit 48 (2026-12-03, records only, key 5.1e48): the south and east march forts

The sphere master's follow-up: all three march forts (LIZARDMEN-CENSUS 5.3: 818,1531 / 843,1546 / 853,1540) belong to
the Sultanate and get a road from Erehwon. The Lizardmen's frontier posts stay theirs: South-Rim Muster 820,1546,
Gold-Lode Watch 856,1624 and Tuatara 818,1554. `edit_548_records.py`:
- The south watch fort (`smarchs0001`, 843,1546) stood inside the Lizardmen's polygon. One shared vertex, 840,1551,
  goes into both borders: the Sultanate's edge 837,1537 -> 885,1556 and the Lizardmen's 882,1553 -> 751,1516. The fort is
  then 4 px inside the Sultanate and 5 px north of the Lizardmen's border, and the Muster stays 3 px inside theirs. The
  script refuses to write if any fort or post would land on the wrong side.
- The east fort is the Beacon (`sbeacon00001`, 853,1540), which was already inside.
- Both join `xanadu-lake-shore` in SITES.json with a corridor from Erehwon (regMerged 5.1e48). test_smodel section 38.

## 5.1 edit 49 (2026-12-04, key 5.1e49): Mount Abora's island made hilly

The owner, 2026-12-04: "We may need to make the rest of Mt Abora's island more hilly / ridge lines, to be more realistic."
After edit 46 the cone stood on the old long isle's platform, flat at -220 to -330 m, and the Xanadu sphere's ground (01)
showed a perfect cone on a plain. `edit_549_abora_ridges.py` gives the isle an eroded stratovolcano's landform. Every name and
number is in one table at the head of the script:
- **Five spurs**, radial ridges down the flanks (bearings 10, 100, 170, 240 and 300 degrees; 7-10 km long). Each raises the
  cone's own ground by 260 m from 4 km out, easing in from 2.8 km and out over the last 2.5 km. Each is a Gaussian 1.2 km wide.
- **Gullies** between them, 3-7.5 km out and more than 25 degrees off every spur, cut up to 200 m (deepest at 4.5 km). A cut
  never takes a cell under 60 m over the lake.
- **The east cone**, a parasitic cone on the isle's spine at 848,1501, 15.5 km east of the summit. Its crest is 380 m (900 m
  over the lake) and it is 4.5 km round. It stands between the Azure Dream's summit station and the north-shore village.
- **The east ridge**, a lava-flow ridge from the east cone along the spine toward the east end. Its crest falls from 120 m to
  -140 m, and it is 1.6 km wide.
- **Held byte for byte**: the summit and its first ring of cells (the cone itself); the Dream Road's corridor, x 844-846 by
  y 1499-1503 (the cove head, the relay and the summit station, so the signal line's ground is the same); and the 2 x 2 cells
  under every seat: Grēṭ-Āil's pin, the summit station, the three villages, Phēr, Erehwon and Ōlḍ-Thalaba.
- Only the isle's own dry cells change: 67 of its 111 (61 raised, up to 612 m; 6 cut, up to 198 m). No lake cell or other
  land changes, so the shoreline and the water raster (`wl.png`) are the same cell for cell.
- **Relief**: on the isle more than 5 km from the cone's centre (92 cells), the ground spans 900 m (it was 438 m). Its
  standard deviation is 170 m (was 94 m), and the mean step between neighbouring cells is 243 m (was 160 m). On the flanks,
  3-7.5 km out, the standard deviation is 328 m (was 305 m). The east spur's cell, 842,1499, is 523 m, with the gullies beside
  it at -138 and -119 m. The east cone stands 600 m over the saddle at the summit station (-222 m).
- `lf_abora` takes `spurs`, `gullies`, `flank_cones` and `ridges` (in px and metres), so a bake at 1:1 can sharpen the lines the
  2 km cells hold. Its kind is still `stratovolcano`, which `core/world/41l` reads and does not draw again.
- The rasters follow through edit 32's `finish`. The paint, relight and climate change only round the isle, except `ct.jpg`:
  its re-encode moved 377 pixels elsewhere by 9-16 levels. That is the open re-encode bug (SWEEP-2026-12-03); it is not this
  edit's ground.
- On the model the isle is an island. Three cells of water, about 6 km, part the cone's north foot from Phēr's shore. The
  "peninsula with Phēr at its root" in the sphere's compressed view is the compression closing that strait, so Phēr's shore
  is not touched.
- test_smodel section 40 runs five checks, each on the model (it must pass) and on a faulted copy (it must fail): the summit,
  Grēṭ-Āil's pin and its cells, the shoreline (a hash of the water over 826-866 x 1486-1512), the ridge relief, and every
  seat's cells within 1 m.
- Owed downstream: re-cut `openworld/xanadu-lake-shore`, `openworld/xanadu-north-shore`, `openworld/xanadu-oidong-highrift` and
  `settlements/azure-dream`'s region (its box, 828-864 x 1490-1536, holds the isle). Then re-verify the Azure Dream's pages.
  With the corridor held, `signal-lamp`, `signal-relay` and `summit-crest` should stand, but the cubic upsample reads one more
  cell each side, so the summit station's ground can move a few metres. Also re-bake the Xanadu sphere's lake box (01) and
  the Erehwon station (`godot/data/erehwon-vale`), and any shared-sky far land that sees the isle (Erehwon's, Phēr's, the
  Beacon's).

## 5.1 edit 50 (2026-12-04, key 5.1e50): the strait between Mount Abora and Phēr widened

The owner saw the Xanadu sphere's 1:30 strip shots and wrote: "the island may need to move closer to the lake center". On the
model the cone already stands at the lake's water centroid (840.1,1499.2). The strait was narrowest, 6 km, between Phēr's
headland and Abora's north-east foot (x 841-843), and 8 km north of the cone. Given those numbers, the owner chose "Widen the
north strait". (The cone's look, "too thin", is the sphere's ground session's, through Abora's lens.)

Phēr's shore is one feature, built by edit_517_pher.py and the Phēr session: the town on the bench at the caldera wall's foot,
the headland and the cove's east point (`lf_pher_*`), and the Swīṭ Siṭrīm down its ravine. `edit_550_pher_strait.py` moves
it whole, as a warp in y over the north shore at x 838-846 (half the shift at x 837 and 847):
- From row 1489 down, every cell takes the ground and water 2 cells south of it, so the bench, its lip, the cove and the
  strait move 4 km north. They are sampled on whole cells, so every value is one that was there.
- Above, the wall eases the shift in, from 0 at row 1481 to 2 cells at row 1489. The rim plain does not move; the wall
  steepens a little.
- Rows 1493-1494 take the strait's own water. Nothing south of row 1494 moves, so Abora's isle and edit 49's ground are the
  same.
- Phēr's pin moves from 843,1491 to 843,1489 (in `defSetts`, `SETT_ADDED`'s copy and `SETT_MOVED['5.1e50']`). Its four cells
  hold the heights they held (-447, -260, -495, -495 m). The headland, its tip and the east point move 2 cells north, and the
  stream's ravine and mouth move with them (mouth 842.25,1489.55; 25.1 km, was 29.1).
- 130 cells change and 20 land cells become lake; no water becomes land. The strait is 10 km at the pinch (was 6) and 12 km
  north of the cone (was 8). It is 10 km or wider in every column from 836 to 848.
- The rasters follow through edit 32's `finish`.
- test_smodel: section 17 (Phēr) and the vale ring's check read Phēr at its spot by the `edit_550` key. Section 40's shoreline
  hash leaves out this edit's window. Section 41 runs four checks, each with a faulted-copy negative: the strait, Phēr's pin and
  ground, the headland records and the stream, and Abora's isle unchanged.
- Owed downstream: Phēr's own plans and pages, laid on the old spot:
  - `settlements/pher` (its target and `89zp-ph-site.js`);
  - `openworld/towns/pher/town.json`;
  - `openworld/xanadu-north-shore`'s plan and verify;
  - `core/region/data/xan-tune.js`;
  - `tools/route_tracks/xanadu.json`;
  - `openworld/SITES.json`'s rows;
  - `core/world/bake_towns.py`.

  Re-cut the same four regions as edit 49 (`xanadu-lake-shore`, `xanadu-north-shore`, `xanadu-oidong-highrift`, the Azure
  Dream's region), after edit 49 or with it.

## 5.1 edit 51 (2026-12-07, key 5.1e51): Lake Erehwon's rivers and inland villages; Thalaba's river joined

The owner, in the xs01 session: "I want to add a couple more rivers with realistic erosion. We'll also have e a few inland
villages of 750-1k plus 2 associated hamlets each. Also, look at Thalaba's river - it looks disconnected and I doubt it's
taking the most direct path to the lake". The marks were drawn on xs01's map (drawn metres east and south of px 960,1540).
`edit_551_erehwon_rivers.py` takes each to model px by inverting `openworld/xanadu-sphere/tools/world_map.py`'s forward
map, which reads the pins exactly. The owner chose each option the findings left open (Qorī: "Natural mouth"; Erehwon:
"Short stream to Erehwon"; V3: the gentlest cell within 1-2 cells).

- **Thalaba's river.** Solṭ Siṭrīm ran west from Red Drāi's confluence (838.7,1457.6) and stopped 5.7 km short of Qol
  Siṭrīm's head. The land falls the whole way south to Swīṭ Siṭrīm's springs (842,1477), but the 837 column beside that
  line stands about 40 m lower, so the water went west. Solṭ now turns south down the 838 column and the valley already
  falling into Swīṭ Siṭrīm's ravine (40.8 km). The channel was cut 10 m, then deepened where a priority-flood drainage
  still left it (up to 60 m more, nine rounds), until the confluence's water reaches Phēr's cove. Its cells are lowered
  91 m at most.
  - Solṭ ends at Swīṭ Siṭrīm's head (`to: r_pher_swit`; 113 km, was 94.8). Its old west reach (22.5 km) is a dry valley,
    which no tributary joins.
  - **Swīṭ Siṭrīm and Phēr's cove now take Solṭ's whole flow**: 140.6 m³/s at the mouth, width 25 m or more. Phēr's plans
    are affected.
- **Phish-Mārkit's river** (`r_e51_phish`, to be named). It runs from the owner's mark (766,1506) down the land's own
  drainage to the lake at Phish-Mārkit (814,1497): 111.6 km, in a U-valley cut 8-45 m (54 m at most). Its catchment is
  7,468 km², 63.5 m³/s.
  - The river crosses three closed hollows and breached each: it filled the hollow to its spill, cut the spill down, and
    left a small lake at the outlet's bed, silted 12 m deep over the old floor.
  - The largest is the pit by the first village, which the owner asked to become a lake or marsh: 29 cells, floor -507 m,
    spill 120 m. It is now a 17-cell lake at 84 m. The others: 786,1497, a 5-cell lake at 122 m; 777,1502, 2 cells at 650 m.
- **Qorī's river** (`r_e51_qori`): the owner's mark down its natural drainage to the lake about 18 km west of Qorī
  (823,1500). 61.1 km, cut 50 m at most, 26.5 m³/s; no gorge.
- **Erehwon's stream** (`r_e51_erehwon`): from the high ground behind the city (836,1512, 547 m) to the lake beside it.
  14.1 km, cut 36 m at most. The owner's mark south-east of the city drains away from the lake, so no river is drawn from it.
- Every new river's catchment and flow come from the drainage: the cells that reach its mouth, the rain on its course,
  30 % run off. Every river kept downhill.
- **Three inland villages** of about 900 (`se51vill001`-`003`), each with two hamlets (`se51h0011`-`0032`) on
  core/hamlet's rules: at most 500 people each, sited on the resource worked.
  - One hamlet is on low ground by the water (farming, irrigated in BSk); the other is on the upland (ranching).
  - Hamlets stand 4-8 km from their village, on dry ground of at most 8 % a cell, 6 km or more from any pin.
  - Each pin is "(to be named)", in `defSetts` and `SETT_ADDED['5.1e51']`.

  | Village | Px | Ground, slope | Climate | Farming hamlet | Ranching hamlet |
  |---|---|---|---|---|---|
  | west of Phish-Mārkit | 795,1504 | 163 m, 2.6 % | Cfb | 793,1501 (by the new lake) | 799,1504 |
  | south of Erehwon | 865,1525 | 452 m, 4.8 % | Cfb | 868,1527 | 865,1529 |
  | east of Ālph-Hēd | 916,1497 | 1,659 m, 2.2 % | Csb | 920,1497 (rain-fed) | 914,1494 |

  The third village's mark (911.8,1501.2) is on the scarp face over the lake (about 100 m a km). The owner chose "Plateau
  rim": it stands on the plateau's nearest cell at 1,600-1,720 m and 4 % or less, 11.8 km north-east of the mark, at the
  rim's edge (the scarp falls away a cell south of it).
- Thalaba's, Phēr's, Erehwon's, Grēt-Āil's and Ōld-Thalaba's cells are held. 101 cells change. 19 are raised: the silt in
  the hollows. The rasters follow through edit 32's `finish`; 39 cells change climate class.
- test_smodel section 42 runs five checks, each with a faulted-copy negative:
  - the water runs from Solṭ's confluence to Phēr's cove, and down each new course to the lake, with no hollow on the way;
  - Solṭ's and Swīṭ's records;
  - the hollows' lakes;
  - the nine pins;
  - the held cells.
- Owed downstream:
  - xs01 re-bakes the drawn ground;
  - Phēr's plans (Swīṭ Siṭrīm's new flow);
  - Thalaba's plans (its river now runs past the town's west side to the south);
  - the regions that cover the lake (`xanadu-lake-shore`, `xanadu-north-shore`) are to be re-cut.

## 5.1 edit 52 (2026-12-08, key 5.1e52): the Ālph's gorge below Theodiga's broken dam, seen from Qiblai

The owner, in the xs01 session ("Send it"; "rework the alph with model work to make a suitable cascade", "near the current /
original theodiga position but have distant sightline from qiblai"). xs01 draws Theodiga's ruin at half scale (200 m tall, 320 m
span) 500 m below Theodiga's drawn point; it holds Lake Erehwon at its Notch's sill (-520). Before the edit a ridge and the
gorge's meander spurs hid the dam from Qiblai's lookout by 184 m drawn (to the crest; 244 m to its mid-height).
`edit_552_alph_gorge.py` takes xs01's drawn marks to px (edit 51's `drawn_to_px`) and its drawn heights to real ones
(version c: x sqrt(30)); "Drawn heights and sightlines" above has the method.

- **The dam's reach**: from the axis (912.54,1540.54, on the old course) the floor drops to real -1,270 (drawn -657) and
  holds for 9 px (700 m drawn): read back at drawn -658.0 to -657.1. Its walls stand 380 m drawn over the foot at 3 px; the
  canyon at the crest's height is about 309 m drawn wide. Nothing upstream of the axis is cut: the step is the dam's face.
- **A straight gorge** from the axis on the line to Qiblai's lookout (923.58,1587.44) through the notch (920.21,1573.14),
  33.5 px; it cuts through the old meander's spurs, whose bends are left as dry hanging valleys.
- **The notch**: the floor 1.9 px either side of the line (300 m drawn), walls 1,200 m a px; cut 292 m drawn on the line
  (2,274 m real at most).
- **The cascade profile** (drawn): -657 to -658 along the dam's reach; a 5.4 m step (30 m real) at 19 px; -670 at the
  notch's lip, then **the falls: 42 m drawn, 230 m real**, at the notch, where Qiblai sees them; an 8 m step (44 m real)
  half way down the lower reach; the mouth 4.7 m over Lake Qiblai (-1,685 real, drawn -732.7).
- **The lower reach** bends south-east under the lookout and enters Lake Qiblai at its west end (936,1596), 28.6 px below the
  notch. The old lower course (south-east of 918.5,1566) is a dry valley; its own water still reaches the lake at 942,1594.
- **The lookout**: the slope between it and the bend stood over the line; 9 cells cut to a terrace 300 m real (55 m drawn)
  under the line to the dam's mid-height, 0.9 px round the lookout left as it was.
- **The sightline** from the lookout's ground plus 2 m (drawn), on the model: clears by 55.0 m drawn to the dam's mid-height,
  60.2 m to its crest, 30.4 m to 30 m over its foot (all were blocked: -244, -184, -302).
- **The Ālph's record** (r070) keeps its 21 points to 911.5,1539.5 and takes 32 new ones from the axis; its bed falls all
  the way (-522.8 to -1,685), its flow 412 to 520 m³/s, its mouth 936,1596 (was 941.3,1591.8), 130.6 km (was 138.3).
- The water from Theodiga's arm runs through the notch to the lake's west end (a priority-flood, no hollow on the way); the
  carve made no closed hollow. 293 cells lowered, none raised; Lake Erehwon (857 cells at -520) and Lake Qiblai (888 at
  -1,685) untouched; Theodiga's, Qiblai's and the Landing's cells held. The rasters follow through edit 32's `finish`:
  304 cells change climate class (the gorge's floor 1-2 km lower: Cfa, Aw and XV).
- test_smodel section 43 runs six checks, each with a faulted-copy negative: the water's run, the dam's reach floor, the
  sightline, the Ālph's record, the two lakes, the held cells. Section 34b (edit 44: "only land inside the Oidong Valley's
  polygon moved", the rain outside it) compares against a base whose window holds the gorge: once `edit_552` has run it
  leaves out edit 52's changed box (and that box 6 px wider for the rain). 478 checks pass.
- Owed downstream:
  - xs01 re-bakes the drawn ground and checks the sightline, the dam's reach, Erehwon and the downhill run on it, then takes
    RTX shots;
  - `openworld/xanadu-oidong-highrift` (its box 746-1636 x 1384-1714 holds the gorge) is re-cut with this edit;
  - Theodiga's and Qiblai's plans (`settlements/theodiga/PLAN.md`: the town on the east rim; Qiblai's lookout and the falls).

## 5.1 edit 53 (2026-12-08, records only, key 5.1e53): Theodiga's pin on the east bench above its dam

The owner chose site A+ for Theodiga's modern town: the east bench above the broken dam edit 52 seated, about 320 m drawn over
the crest. The Theodiga port session laid the town there (`settlements/theodiga/world/lay_town.js` PLACE: x 1140, z 40 in the
dam frame). `edit_553_theodiga_pin.py`:
- **The target, drawn**: `xa_dam.gd`'s AXIS_SPHERE (-231127,-63303) + 1140 across the river (east) + 40 down it, on the
  river's bearing (0.33, 0.94): **-230042,-63642**. `drawn_to_px` gives **927.046,1538.812** (was 908,1535); it draws back
  within 0.04 m. The pin is 1.14 km drawn from the axis; the move is 1.35 km drawn (19.4 px, 39 km, on the model).
- The pin is on dry land at 1,661 m, inside the Sultanate. Both copies of the record in `60-settlements.js` (defSetts and
  the 5.1e14 entry) take the new px, and SETT_MOVED gets `'5.1e53'`.
- **The seat**: the town table seats it on the X1 bake's real ground, **1,658.6 m**. The drawn bake reads about -124 m at the
  drawn point (version c's transform of the same ground). The port session's town-ground bake (the drawn region's
  `height_at`, dam placed and cut) reads -122.6 there, so the two agree. The brief's -151 m was the mean of the lots'
  seats (the town spans about 86 m of height), not the ground at the centre (the port session, 2026-12-08). A drawn
  height never goes in `seat_m`.
- `bake_town_table.py` re-baked: `towns.json` carries Theodiga at x -65908, z -2376 and `scale_model` 5.1e53. The old pin is in
  `STALE`. The re-bake also took xs01's newer X1 seats for Qiblai (-1,869.67, was -1,868.39) and the old Theodiga.
- test_smodel section 44 is gated on SETT_MOVED's key. It checks the pin (dry, in the Sultanate, the old px gone), the drawn
  round trip (5 m) and the table's row, each with a negative.
- Owed downstream: xs01's drawn bake (`index.json` "towns") still holds Theodiga's old drawn point (-231386,-63749) until
  `bake_drawn_ground.py` runs again. `openworld/xanadu-oidong-highrift/data/region.json` holds the old pin until its next cut.

**Lessons (edit 53).**
- **Two frames, one name.** "The sphere's frame" is linear in px in `towns.json` and the X1 bake (`x = (px - 960) * 2000`).
  It is xs01's drawn metres in the drawn bake, in `xa_dam.gd`'s AXIS_SPHERE and in a Godot `--drawn` scene. The brief's
  "127 km under the reservoir" compared the table's real x with the drawn axis. On the drawn map the old pin stood 550 m from
  the axis. Before acting on a distance, say which frame each number is in. Convert drawn to px with `E551.drawn_to_px`,
  and px to drawn with world_map's `W.forward`.
- **Seats follow the table's frame**: `seat_m` is real ground (an own bake, the X1 bake, or the model). A drawn height
  (version c) never goes in it.
- **A fresh worktree has no X1 or drawn bake** (both git-ignored). Without the X1 bake, `bake_town_table.py` falls back to the
  2 km model seat for every X1-seated town, and the diff then touches eleven rows. Junction a sibling worktree's
  `godot/data/xanadu-ground` and `xanadu-drawn` in read-only (`mklink /J`), and re-bake before the edit to see that
  bake's own drift.

## 5.1 edit 55 (2026-12-23, records only, key 5.1e55): the bandit camps that are scoped and built

The owner: "it can start by pinning the bandit camps that have been scoped and had their assets built". `edit_555_bandit_camps.py`
pins nine main HQs of eight bands (BF-04, 05, 08, 08b, 08c, 11, 12 and 13; the Dust-Devils have a summer and a winter camp) as
outposts, as the Rare Devisers' camp is: the map has no camp type. Each stands at the px its kit's plan settled on, which for BF-05
and BF-08 is later than the scope's first row or the sim's template. `MAP-LOG.md` lists the camps left out and why.
- No raster, region or `SITES.json` row changed, and `towns.json` holds no camp. test_smodel section 45, with negatives.
- **The resource re-bake was not run** (`geology.py`, the ledger): `MAP-LOG.md`, "Owed".
- `probe.py "Name=px,py" ...` is new: ground, relief, water, regions and nearest pins at a px. Run it before writing any pin.

**Lesson.** Check a camp's px against its plan's own height before pinning: BF-06's agreed px reads 5,425 m where its plan
wants a graben floor at 1,680 to 2,450 m, and BF-14's reads -1,189 m for -1,700.

## 5.1 edit 56 (2026-12-23, terrain, model key `edit_556`, key 5.1e56): the straight wall in the far west

The owner: "Yes, fix the wall". Between rows 1209 and 1210 the ground stepped up about 1,900 m (2,900 m at most) in one cell, dead
straight, from the canvas's west edge to px 60 (120 km).
- **Cause**: commit 260b90d44. `build_425_master.py`'s Firebliss pass works in a box whose top row is 1210 (`y0_fb`), and its western
  map-edge barrier (9,250 m and up) filled every row of the box, so it began at full height on the box's edge. The revision
  before it (68b6aa22b) steps 37 m there.
- **Repair** (`edit_556_west_barrier.py`): the barrier fades in southward from the old line over about 50 to 110 km along a noisy
  front, over the ground that stood there before (`edit_556_old_ground.json`). Ground is only lowered; nothing changes north of row
  1210, east of px 84, south of row 1290, or in or beside water. No pin or lake stands on it. Then edit 32's `finish`.
- **The paint**: the old wall's colour line and shadows were in the four painted maps, and a relight does not take painted shadow out.
  The terrain and satellite paint of 68b6aa22b comes back where the barrier is gone (`edit_556_old_paint.npz`), and the rain and
  climate paint take today's colours under that revision's relief. 36 climate cells changed; river, vent, lake and pin records did not.
- `python tools/scale-model/edit_556_west_barrier.py --dry preview.png` draws before and after. test_smodel section 46, with negatives.
- Drawn tiles to bake again: `MAP-LOG.md`, "Told to others".

**Lesson.** A pass that works in a box must reach zero before the box's edge, or it leaves a cliff the length of the box. Difference
the row on each side of every box edge before saving.

## 5.1 edit 57 (2026-12-23, records only, key 5.1e57): the last three built bandit camps

The owner: "Pin all three". `edit_557_three_camps.py` pins BF-06 Glass-Eaters (1382,1128, 2,281 m), BF-07 Tin-Skulls (1119,1402,
392 m) and BF-14 Ifrilen (1289,897, -1,720 m) as outposts, where the recorded spots did not fit their plans (edit 55's lesson). It
uses edit 55's guards. test_smodel section 47; its negatives put each camp back on its old spot. The resource re-bake is still owed.

## 5.1 edit 58 (2026-12-24, records only, key 5.1e58): Solta's pin on the lake's north side

The owner: "Move the pin", "Jabal's shore" (in the Greater Xanadu session), then "Yes, match the game". `edit_558_solta_pin.py` moves
Solta from 1169,1150 to **1168,1124** (-962 m, 52 km north), where the game stands the town (`se-expansion-pins.json`, f67c6ecc1), in
all copies of its record and in `SETT_MOVED`. `towns.json` holds no Solta row. test_smodel section 48, with negatives; `MAP-LOG.md` lists
the files that still hold the old spot.

**Lesson.** A pin marks the town, not its works: Solta's pin is 32 km from the lake, and its pans lie south of it by the water. Ask what
stands at a px before calling it wrong.

## Cutting a region out for the open world

`extract_region.py <page.html> <regions> <settlements> "<region name>" <out dir>` reads the same page (no edit) and
writes what an open-world build reads: the heights and water on their own grid, the climate class, rain, temperature,
the biome overlays (smaller wins an overlap; uncovered pixels take the nearest overlay), the region's mask, the
drainage network, the named rivers (`DATA.rivers`: the course every 4th point with the carved height under it, a
width and a water depth), the settlements inside the polygon and the canyon candidates for each ruin. The escarpment's
sharpening is kept off a named river's corridor (off within 3 cells, back by 6): the river's descent is the owner's. `openworld/little-demo/`
is the first user (its README.md says how to refresh it). `--add <polygons.json>` (2026-10-15) adds more polygons to
the cut, a JSON list of `{name, map_px}`: the box covers them all and the mask is the union (`region.json` region `added`,
`union_km2`). The isle demo uses it for the two areas its owner added (`openworld/isle-demo/source/added-areas.json`).

**Overlays and the old waters (2026-10-20, `biomes/nsemiarid/PLAN.md` section 3).** The regions in `OVERLAYS` (`floodzone`,
`dam`, `dam 2`) are layers that own no ground: they stay out of `biome.png` and are written, as drawn, one bit each to
`overlay.png` (`region.json` `overlays`: bit, name, the build that draws it). The owner's tool polygons (`Region 65`) are
no biome either. Where the page carries `DATA.palaeolakes`, `palaeo.png` (one bit per body, on the height grid, dilated
`PALAEO_PAD` cells: the world's own contour at the level draws the shore) and `region.json` `palaeo` give each dam lake
(level, sill = its notch's floor, the bathtub ring's 30 m, the water over and under the sill, its remnant lakes today),
the **flood lake** (every dam lake's water over its sill pooled where the last breach ends, from that body's level today:
4.21 gives 834 m over 79,930 km2) and the dams and floods' courses in px and metres. Both only when they reach the box,
so the other cuts are unchanged. `openworld/north-basin/` is the first user.

## To do on the model (owner's list)

- **Done in 4.23 (2026-10-26, `edit_423.py`; the page republished as version 87): the Godthrone's summit** (the owner, 2026-10-26; `biomes/godthrone/PLAN.md` section 1). On 4.22 the
  summit is not a peak but the raster's ceiling: a table of 8,416 km² (100 by 108 km, centred on px 575,937) flat at
  17,098 ± 9 m, the volcano cut off at `hi`. The edit:
  - **Raise the ceiling**: `DATA.hi` 17,100 -> 27,000 m and re-encode `h` and `wl` (the step goes from 0.30 to 0.45 m).
    The page, `edit_422.py` and `extract_region.py` read `DATA.lo`/`hi`; `assemble.py`, `edit_heights.py`, `features.py`
    and `inner_wall_smooth.py` hard-code `LO, HI` (records of past edits, never run on a later page: update the
    constants anyway).
  - **Rebuild the top** above ~14 km only (eased in from 14 to 17 km, nothing lower moves): the flanks' own slope carried
    up to a **summit caldera rim at ~25 km** (0.07 atm on the model's formula), an Olympus Mons-style nested caldera
    60-80 km across and 2-3 km deep, its floor ~22 km.
  - **A summit vent** on the caldera floor in `DATA.vents`.
  - **Climate there**: class O over the new ground; rain stays 0, so no river moves. Relight. **Do not carry the lapse
    rate past ~17 km**: 4.22 already reads a mean of -82 °C on the clipped table, and -6.5 °C/km more would put the rim
    near -135 °C. Below ~0.1 atm the ground's temperature is set by sunlight, not by the air (Mars: a mean near -60 °C,
    days to +20, nights to -80), so hold the mean at about -75 °C above 17 km.
  - **The docs**: `LORE.md` (the model's height range, the Godthrone's height, the note below); `biomes/throne/NOTES.md`'s
    pressure table; `biomes/WORLD.md`'s raster line; `biomes/catch/PLAN.md` (its walls run to the new summit);
    `openworld/ANCIENT-ROADS.md` (the summit moves from px 574,909 to ~575,937, and Pluton's tunnels climb ~8 km more
    over the same ~270 km).
  - **A lore note for `LORE.md` §2, "Why Krator is volcanic"** (settled with the owner 2026-10-26): Krator is a moon
    locked to its gas giant, flexed and heated by tides from an orbit kept slightly eccentric by its sibling moons
    (as Io's is), at **2-5x Earth's heat flow** (Io's is ~25x). It has **no plate tectonics: one thick, unmoving shell**
    (a 3,000 km crater survives only on such a world). It loses its heat as a **heat-pipe** world does, through
    long-lived vents, and the buried flows thicken and stiffen the shell; that shell holds up a volcano of **Olympus
    Mons size**, and a plume that never moves builds it. The volcanism is **focused, not global** (Io, at ~1 cm of new
    rock a year, has no craters at all): the Throne fills the crater's centre as lava filled the Moon's basins, the
    Godthrone sits on its plume, and the Rift and the vent fields take the rest; tides crack the shell into rifts
    without moving it. **The Godthrone's lava is titanium-rich** (the owner, 2026-10-26): black, very fluid, and its
    fountain glass orange, as on the Moon.
  - **As built** (`edit_423.py <4.22 page> <regions> <out>`; `DATA.hi` 27,000 m, every `h` and `wl` cell re-encoded, no cell moved by more
    than the 0.45 m step; the page republished as version 88 after the owner's second brief the same day: *wider, parallel to the
    edges of its polygon, the overall height unchanged, then weathered*): the **cone is a shield that fills the `godthrone` biome
    polygon**: contours run from a round summit rim out to the polygon's outline (each lower contour parallel to the polygon's edges: the
    polygon's radius from the summit, 173-473 km, smoothed 7 deg of bearing so its notches do not crease the cone), at a slope of
    ~0.065 over the 210 km from the rim to the 11 km contour (so the plan's "flank's own slope" now holds), added to the 4.22 ground's
    own relief (smoothed 48 km, detail kept) and fading out toward the polygon's edge so nothing steps; **the peak is unchanged** at
    the caldera rim, **25.0 km** (rim radius 32.5-38.7 km: a 65-77 km caldera), floor ~22 km, a nested pit 900 m deeper
    (the summit vent: px 577.85, 932.59, floor 21,194 m, in `DATA.vents`). ~19,800 cells (317,000 km2) rose, by up to 10.7 km. **Weathering**: a
    stream-power pass (60 iterations; D8 flow accumulation, incision by sqrt(area) x slope, never below the receiver) and a thermal pass
    (slopes over 0.3), nothing within 6 km of the rim, none cut over 1,200 m (mean cut 110 m, p99 600 m): radial gullies on the flanks.
    Painted maps relit; the page's rain, temperature and wind already read "airless" above 9 km, so no climate raster moved and class
    O stays. The legend reads "8-27 km". Not redone: `DATA.rivers`' own heights (the one river in the polygon, Qol Drai, keeps its
    4.22 `source_m`/`mouth_m`; its course still falls), the lakes (nine water cells, untouched). Still to do: the docs of other builds that
    quote 17.1 km, `biomes/godthrone`'s heights on the open world, and a re-extract of any region that holds the cone.
  - **The two candidates, done the same day (the owner asked; the page is version 89)**: **the blood river** (the plan's "carried ~25 km on" turned out to be
    already on the model: Qol Drai (r442) ends at px 554.7, 1133.6 where Siwipt Sitrim (r272, perennial, 43 km) begins and runs to the Rift's lake at -717 m): r442 is
    made **perennial** (+4 m3/s the whole way for the brine and the ice belt's melt: 13.3 m3/s at its mouth, 16 m wide), **renamed Red Riwa**
    (Xanadui, "red river"; the owner's to change), joined to r272 (+4 m3/s, 14.4 m3/s at its mouth), and drawn in dark red (178, 52, 42) on the satellite and relief
    maps; **the flank vent**: a small cinder cone in `DATA.vents` at px 620.8, 815.2 on the 4,973 m ground at Godstep valley's head (the highest ground of the 4.4-5.0 km band
    inside the `godstep valley` polygon; scale 0.18, radius 1.8 px). Not redone: the river audit's water books (`DATA.hydro`) and the Rift lake's inflow figure.
  - *Candidates, awaiting the owner* (2026-10-26; both now done, above):
    - **The blood river** (`biomes/godthrone/PLAN.md` section 4): Qol Ḍrāi (r442, from ~5.3 km below the Godthrone's
      ice belt) made perennial, fed by the bloodfalls' brine and the ice belt's melt, and carried ~25 km on from its
      4.22 end (px 555,1134, 1,208 m) into the Rift's lake at -717 m (px 541,1156). Rerouted the 4.22 way (`edit_422.py`'s
      routing), its new name the owner's.
    - **A flank vent at Godstep valley's head** (`biomes/godstep/PLAN.md`, station 3): a small cinder cone on the
      Godthrone's north-east flank at ~4-5 km, in `DATA.vents`.
- **Done in 4.22 (2026-10-23)**, above: Pinnacle Rock's knoll, the Cut's floor, climate and north mouth, the great lake at the Rift's head (and Ledge moved to its cliff), the Yeti's valley, the Bowl's lake effect, the Catch as a closed basin. Still to do from them: re-cut `settlements/pinnacle-rock/region/` and any region holding the Cut or the Catch.
- **Done in 4.21 (the owner asked, 2026-10-19): the Lake of Shim**, above. Still to do from this item: refresh
  `openworld/little-demo/source/` from the live collections. Almua's river is drawn (Dip Rivrh, above).
- **The Lake of Shim** (still pending: it waits on the Shim build; not in 4.22. When the Shim build is done, settlements/shim/PLAN.md; the owner, 2026-10-18). The region
  polygon "Lake of Shim" (`rshimlake0001`, about 32 by 12 km, px 376-382 by 780-796) is already in the artifact's
  `regions` collection and Shim's point (`sshimrest01`, 382,788) sits on its eastern shore. Carve it as the Bay of Voth
  was carved (`features.py`), but at the land's level there, not the sea's: the bed a few metres under the lake at the
  shore and 20-30 m at the middle, banks eased over about 2 px, the level the lowest shore cell's so it holds. Then
  re-run the river audit (the reroute, as `edit_422.py` does it; not `edit_rivers.py`, the 4.21 edit) so the Shim river
  (r000) enters from the south and leaves north, record
  the lake with the others, relight, reclimate, repaint, publish, and refresh `openworld/little-demo/source/` from
  the live collections (which have lost the 2026-10-05 export's duplicate settlements and hold Voth at 470,688).
- **The Ancients' highways** (the owner, 2026-10-23; `openworld/ANCIENT-ROADS.md`): a network layer on the model
  (`DATA.ancient_roads`), routed over the heights between the Ancient sites, with its tunnels (the Rift line under the
  Outer Wall, at least one route under the Inner Wall), shown as a layer for the owner to review, and carried by
  `extract_region.py` as the rivers are.
- **Pinnacle Rock's mesa, at its new spot** (the owner, 2026-11-10: "add mesa change to list for next scale model run";
  `openworld/PLAN-SITES.md`, `openworld/pinnacle/KNOWN_ISSUES.md`). The record moved on 2026-11-10 from 1027,681 (where 5.1
  had left it in the NE rim's savanna) to **1007,686**, a knoll on the savage hyperjungle's north-east edge (-1,287 m,
  110 m over its round). The move is in `model/src/60-settlements.js` (the default and `SETT_MOVED['5.1e2']`), but not
  yet in the published page or its database. The open world's ground there has no mesa: the rock is
  `settlements/pinnacle-rock`'s own landform, built from its layout (`src/40-pr-layout.js`). The mesa is about
  1.2 x 0.8 km (r ≈ 490 m, elongation 1.5, turned 90°), 250 m to its cap rock with a 30 m stepped shoulder, the Garden's
  mesa (55 m) and the Heart (110 m) on top. That is smaller than one 2 km pixel, so the model alone cannot carry it at
  1:1. On the next run:
  - **Raise the knoll's cell** so the 2 km heights hold the mesa's mass.
  - **Record the mesa as a landform** (`DATA.landforms`, with its centre, outline numbers and heights as the layout gives
    them), and have `extract_region.py` carry it into `region.json`, as it carries the vents. Then `core/world` can stamp
    it onto `WORLD.H` at 1:1 (core/terrain's relief stamp, as the rock's page builds it), and the camps, tracks and
    flora plan round a real rock.
  - **Republish** the page with the record's move.
  - **Recut** `openworld/pinnacle` and `settlements/pinnacle-rock/region/` at the new pixel, then rebake the site
    (`core/world/bake_sites.py pinnacle`).
- **Record edits waiting on the owner** (offered 2026-10-23, not done):
  - ~~rename the political region **"Crag Men"** to **"Talovolci"**~~ (done in 5.x: "Talovolci Chiefs");
  - ~~rename the biome polygons **`e inner wall` → `e highlands`** and **`e highlands` → `painted highlands`**~~ (the
    second done in 5.x; the first in **5.1 edit 3**, 2026-11-11);
  - **the Rift's settlements** reworked (names, places, types) with Arccube fixed (`biomes/riftrim/PLAN.md` section 12):
    **open**, waits on the owner's design;
  - the **Sanctum** (the Eternal State's arcology) placed near Centrum (`LORE.md` §6.19): **open**, held (2026-11-11);
  - notes on **Carcosa** (the Yusar's core) and **Henge** (a large Yusar segment), the cybernetics tribe's seats: **open**,
    held (2026-11-11);
  - ~~a region **"Stalker Peaks"** east of the Catch~~ (done in **5.1 edit 3**, 2026-11-11: `rmwstalkerpks`, geographic).
  Done on the model 2026-10-23: **Ledge** moved to the great lake's north cliff (px 165,1000; with 4.22); **Mantis** moved to the Bowl's oasis (px 841,834); **Daridel** moved into the cloud forest
  (px 528,687); **Stair** moved to the springs' hollow in the Catch's interior hills (px 834,1112), the Hill arcology's site. **`rift rim`** split into **`rift rim N`** (the old record, renamed and trimmed to the w rift highland's border) and **`rift rim S`** (`rmvriftrims01`, with the west bend south of the highland).
