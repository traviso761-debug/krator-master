# Krator: to do

A working list. Items marked *(Menagerie)* come from reading the World Menagerie (its own private repository,
`JAT117/WorldMenagerie`, since 2026-12-23; paths below are in it, and older notes elsewhere that cite
`host/WorldMenagerie/...` mean the same files there). Its code is read for ideas only: anything taken is
rewritten as a Krator fragment, never imported (`tools/check_insulation.py`).

**Godot tags.** The repo-wide audit and port plan is `GODOT-PLAN.md`; it uses these tags. Godot is the only target (owner, 2026-12-15): new generators may be written in Godot directly, and the three.js builds are the source to port from. The port works when **what** a thing is (data) is kept apart from **how** three.js draws it
(`biomes/GODOT.md`, `core/atmos/GODOT.md`). Each item is tagged:

- **[G data]** engine-neutral: an algorithm or data that crosses over through the exporters as it is. This is
  the most valuable kind; do these as data first, drawing second.
- **[G shader]** a shader trick that rewrites directly into a `.gdshader` (often through the global shader
  parameters `core/atmos/GODOT.md` already defines).
- **[G native]** Godot has this built in. Worth doing in three.js only for the preview; don't port it.
- **[web]** browser or three.js only. No Godot value.

Prefer items that are straightforward to port. **Godot order:** (1) the carver's floor and blocker list,
which becomes collision shapes and the navigation mesh source; (2) the land-cover map, which becomes the
terrain splat texture and the placement input; (3) the minimap drawn from exported data.

**Counts:** tags used: about 52 [G data], 27 [G shader], 17 [G native] and 18 [web] (some items carry two, and the legend above uses one of each).

## One arid-and-mountain region of six provinces in the open world *(scoped 2026-11-24; `openworld/catch-bowl/`)*

The owner's eight-item brief plus *"Include se outer wall and stalker range in the Sim as well"*, scoped into six plans
and a reproducible survey (`openworld/catch-bowl/README.md`). Nothing is cut and nothing is drawn.

> **A NEW SCALE MODEL IS BEING MADE** (the owner, 2026-11-25: *"i am having gemini make a new model"*), and it changes
> the order of this work: **do not cut the region, and do not apply the map-edit queue, until it lands.** Every
> measurement below and in these plans is against model 5.1. `openworld/catch-bowl/PLAN.md` **section 13** is the full
> account — what does not depend on the model (every census and sim ruling, the hazards, the setpieces, the raids, the
> kit assignments, the lore corrections), what must be re-measured (thirteen rows), that the **reissued pin ids are the
> sharper risk than the heights** and break loudly at `load()` rather than drifting, the four commands that re-measure
> it all in one run each, which of the twenty-two pitfalls can move and which cannot (**P18, P19 and P22, added
> 2026-11-25, survive any model: the rescale breaks 6.4's river beds unless they are guarded; the Catch's authored ridge
> amplitudes are three times what the ground subtends, on all four stations, two still uncorrected; and `STAGE.site` is
> in the 4.22 legacy frame, not the model's**). **Ask Gemini for a rename table
> from old pin id to new**: `SITES.json`, both region tunes and both region tests key on 5.1 ids, and a mapping turns
> the migration into a single pass. `openworld/catch-bowl/MAP-EDITS.md` carries the same warning, edit by edit.

Four things block the build, and each is small:

- **A `trail` way kind** in `ROADS` [G data]. `core/world/42-world-roads.js` fixes `const G=.08, HW=4` (the ruling grade
  and the half-carriageway) as module constants. Every way the Catch wants is a trail: the north road over a 5.3 km
  saddle, the floor's track between the oases, the Twins' Route B. `openworld/xanadu-oidong-highrift/PLAN-TWINS-CROSSING.md`
  W2 is waiting on the same change, so it belongs in core, not in either region.
- **A hazard binding for a region page** [G data] + [web]. `core/hazard` is built and rich — records (`KHAZ.front`,
  `KHAZ.crust`, `KHAZ.night`) **and an ambient bridge** (`KHAZ.provide`, with `VOCAB.ambientKinds` carrying `thin-air`,
  `cold`, `hot`, `dust` and `caustic-dust` whose row names the Catch's black storms, plus `KHAZ.sight` / `seen` / `aim`
  on real aerosol optics) — and `core/atmos/fx` already supplies its fields (`ATMOS.airLoad`, named for the karaburan;
  `ATMOS.gale`, built for the SE outer wall's God-Bore; `ATMOS.dustSeason`). **No fragment of `core/world` mentions
  `KHAZ`.** Proposed: `48h`/`88h` on the shape `48w`/`88s` set for `KWCAMPS`, including the `KHAZ.provide` calls
  (`openworld/catch-bowl/PLAN-HAZARDS.md` sections 4 and 5). Region 2's guides' traps want it too.
- **A fixture binding** [G data] + [web]: one authored thing in one authored place on streamed ground, registered,
  seated on the drawn mesh, streaming with its tile. Proposed `48f`/`88f` (`PLAN-SETPIECES.md` section 1). This is what
  `PLAN-TWINS-CROSSING.md` means by "the Hall's cistern and the guides' torch brackets as fixtures".
- ~~**`biomes/catch`'s stale records**~~ **DONE (2026-11-24)**: all five `CATCH.OASES` records are on their 5.1 pins
  with `people` and `keeper` each, four pages rebuilt and verified headless, the baseline updated. The sand-sea and
  north-fan station sites standing on 4.9 km and 7.0 km of mountainside (`PLAN-TERRAIN.md` P1, P2) are the map
  session's, and wait on the new model like the rest of the queue.

**The owner answered every question on 2026-11-24** (`openworld/catch-bowl/PLAN.md` section 12): **six provinces in one
region** — the Catch, the Bowl, the SE outer wall, the Stalker Range, the Stalker Gate and the **Twins** — 751,000 km²
filled in a 1,280 x 1,052 km box, on the rule *"keep from splitting biome polygons between open world builds as much as
we can help it"*, to be perfected as one build **before** it joins XOH. Consequences: `PLAN-TWINS-CROSSING.md` W1-W6
move out of region 2 and into this region, **region 2's built tube spec (`src/48k-world-tubes.js`) migrates with the
polygon** (its own README admits only A1's first 15 km were inside its cut) and region 2 is recut without the 1,424 px of
`twins` its site squares hold, so its baked hash changes. Also: the **16 MB page cap lifted**, because the region is to
be Godot-native; Bab al-Hawa and Ranger HQ kept and the Twins fort dropped; the SE
outer wall rescaled at the Godsgate's frame and a disc at each tarn, the rest left high and airless; Ranger HQ at 500 on
a salary and a cut of expeditions; **no trail toward Hub 01** and its function a Ranger surmise rather than anyone's
knowledge; Hub 01 endable by a real expedition but not by attrition; `biomes/catch`'s stale records to be corrected; the
Bowl's unnamed village named **Esper**; and **two biome kits owed**, `biomes/stalker-gate` (new) and `biomes/gills`
(which has one source fragment and no build). Eleven map and kit edits follow (that plan's section 11). **No questions
remain open.**

**The canon rename is DONE (2026-11-24)** — `LORE.md` §4 (including Hub 01's three tiers of knowledge),
`biomes/catch/PLAN.md`, `biomes/seouterwall/PLAN.md` §3.3, `ANCIENT-NETWORK.md` §8.8 (with `rift.bowl.parabola-stair`
joining the route list) and `ANCIENT-ROADS.md`. The background, kept because it is the reason the files disagreed:
`openworld/ANCIENT-NETWORK.md` section 8.8 (the owner,
2026-11-11) dropped the Arcbeam-Stair tunnel outright and named the files it breaks without rewriting them. On
2026-11-24 the owner **gave a ruined bore from Stair to Parabola in its place**, which turns a demolition into a rename
and restores `LORE.md` §4's oldest Catch passage word for word (sealed halfway, the northern half stripped by Yuni, the
southern the divers' prospect). The bore's line runs straight down the Godsgate corridor with up to 6.6 km of rock over
it, and Bab al-Hawa's 1,400 m shaft reaches its summit section exactly. **To rename:** `LORE.md` §4,
`biomes/catch/PLAN.md`, `biomes/seouterwall/PLAN.md` §3.3, `ANCIENT-NETWORK.md` §8.8 and `ANCIENT-ROADS.md`. `LORE.md`
§4 also wants one narrowing: nobody has **reached** Hub 01 and returned, but foolhardy rangers got near enough to see an
Ancient facility and come home, and that it is the Stalkers' source is their **surmise**.

The earlier background, both measured:

- **The SE outer wall's cordillera rescale never landed.** Its `PLAN.md` step 6.1 would give the province a 4,850 m
  median with **zero cells over 6,500 m**; the map reads **7,962 m median, 83 % over 6,500 m, max 11,707 m** — while
  step 6.2's Godsgate corridor and step 6.3's five tarns landed **to the metre** (the thalweg runs 2,284-3,739 m at a
  1.1 % median grade; the saddle is 3,620 m exactly). So the pass works and the matrix is an un-rescaled 8-11 km wall
  that the kit's six stations were not designed to stand in. P13; proposed: apply it to the western lobe only.
- **Gemini's three pins.** The owner dropped the Godsgate caravanserai and the Twins fort on 2026-11-16 as "Gemini's
  pin, with no lore" — but `biomes/seouterwall/PLAN.md` 3.3 had given **Bāb al-Hawa** a page of lore on 2026-11-10 (the
  Vent-Shaft Caravanserai: a 40 m Ancient shaft collar still drafting +16 °C air from the collapsed Arcbeam-Stair
  tunnel, the pass's only safe overnight camp), and the owner **accepted** that shaft in the Ancient network on
  2026-11-11. **Ranger HQ** (Yuni's Stalker-watch, the Stalkers' only counterparty) is the same provenance and was
  never put to the owner at all. P6.

Also parked here: the two salt-works pins (Ṣalṭ al-Bān, Solta) are still held off the map (P5); Bāb al-Hawa's pin is
1,205 m up the Godsgate's east wall, 12 km off its own plan's floor (P14); the Tharn crater reads 671 m above its plan
and holds a 6,910 m lake (P15); the Stalkers have no buried pose and no line on the harpoon (P12,
`kits/mechs/KNOWN_ISSUES.md`); `SIM.outlaws` and `SIM.bounty` are approved in
`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` and not built; and `STALKER_TUNE` (S3) and the `EAST_RIFT` join (S4/C6)
are designed in `PLAN-SIM.md` and not written. **S2 is DONE** (2026-11-25): `core/region/data/bowl-tune.js` with its
five trade roads and `BOWL_TUNE.join`, `core/region/tests/test-bowl.js` (29 passed) and
`core/region/tests/test-bowl-join.js` (16 passed) — the Bowl's six places and two hinterlands, the Train of Jabal
re-homed from its off-map pool onto Jabal itself, and 120 days of Xanadu + the Catch + the Bowl as one valley: **281
settlements, 450,619 people, no problems, the books balanced over all three tunes**. One question for the owner falls
out of it (`PLAN-SIM.md` 3c): **the Bowl is ~15 % short of its own grain and grows no tea at all, and Jabal has 15,000
people with no hinterland** — should Jabal have one, or does it eat Xanadu's bread for good?

**What this session owes, as of 2026-11-25:**

- **A GPU-lane `verify.py --assert` on the owner's machine** for the four rebuilt `biomes/catch` pages and for the
  fourteen builds rebuilt when `core/simulation/77-sim-6-trade.js` gained `offset`. This container has no lane, so the
  pages are proven *reproducible* (deterministic builds, baseline updated) and not proven *right*: no render check has
  been run on any of them. Those fourteen were **already** behind `core/` before that change — Mungo's page by 1.17 MB,
  Shade's by 714 KB, and Drum demonstrably so — which is the 2026-10-08 failure mode recurring.
- **Arcbeam has moved** (the owner, 2026-11-25) to px 1120,190 in the arachnoid canyons, 10 km off the
  Shell-Silkhead-Ria route: 332 m of trench at its own 4 km span with rims level to 1-9 m on all four axes, the best
  bridge-city site on the planet. Its carve, its 70 m of deepening (or a drop of its rims from 400 m to 330), the
  road's 10 km dog-leg and its re-dress for a wet canyon are **deferred**, and they belong to whichever region holds
  that pin, not to this one. px 1016,1058 keeps the settlement as *"an arcology TBD of about 10k + hinterlands"* —
  only its **name** is unknown. `PLAN-SITES.md` section 7c (SETTLED).
- **`test-xan-economy.js`'s performance budget** reads 623 s against its 240 s line (393,159 people, 1,299 actors), but
  it was measured against three concurrent node runs and fourteen python builds. To be re-timed on a quiet machine
  before anything is concluded; the other 73 checks pass.
- **Jimjam is 8.2 km from where the model now puts it** (`openworld/north-basin/data/region.json`, measured 2026-11-25).
  The region was cut with Jimjam at px 474,220; the model has since moved it 4 px north, to 745,546 (473,216 after
  `legacy_shift`). It is **the only live drift of this kind**: of the five paired places in the two live regions
  (`isle-demo`, `north-basin`), Jimjam is the one that moved. Not corrected here, because moving a settlement 8.2 km in
  another region's cut is that region's call — either `north-basin` is re-cut, or its `region.json` takes the model's
  pixel. `openworld/outposts/tests/test-outposts.js` now names it and nothing else.
  - **Why it was invisible**: that check measured all three regions' drift together against a one-in-ten tolerance and
    failed at nine of thirty-two — but **eight of the nine are `archive/little-demo`'s**, where the drift runs to 496 km
    (Shade) and means nothing, since nothing is built from `archive/`. The archive is now reported beside the check
    rather than counted in it, so the one finding that matters is legible. A ratio was never the right test for five
    pairs anyway: one in ten of five demands zero.

## The Audio Lab's numeric defaults *(2026-11-10, the second integration pass)*

- **`|| <number>` in core/audio** (check_source ORNUM, 147 findings, recorded in `tools/check_source_baseline.json` when
  `claude/water-migration-merge` came in): `core/audio/tools/soundtrack_engine_code.js` (145, e.g. `vol: tr.vol || 0.85`, where a
  volume of 0 is a real mute), `core/audio/26-core-audio-music.js` line 550 (`scenario.frequency || 1.0`) and
  `core/audio/lab/serve_local.js` line 9. Write them `x == null ? d : x` with the audio work's next turn, run its node tests
  (`core/audio/test-*.js`) and let the ratchet shrink (`python3 tools/check_source.py --write-baseline`).
- **`node core/audio/test-audio.js` fails two checks as the branch committed it** (core/audio is byte-identical to
  `claude/water-migration-merge`): "every clip has a known category" (68 of the 1,007 clips name categories
  `data/categories.json` lacks: `sfx.interface`, `sfx.impact`, `music.motif`, `sfx.voice`, `mus.loop`, `sfx.env`) and "every clip has a
  source page and a creator". Add the categories (or map the clips onto existing ones) and fix the sources in the audio work's next turn.

## Left red by the second integration pass *(2026-11-11; HANDOFF-REBUILD.md)*

- **`tools/scale-model/tests/test_smodel.py`, two station heights from the NE outer wall's merge** (found 2026-11-12 by the scale-model
  re-run, failing on claude/integration-3 before it too): station-garnet is stated at 2,810 m (the Garnet-Mirror Tarn, `biomes/neouterwall`
  PLAN.md and NOTES.md) where the model's ground is 3,352 m, station-vitreous at 2,950 m where it is 4,004 m. The kit's pages stand on
  those heights, so the NE wall's session decides: restate them from the model, or carve the model's cauldron and hollow to them.

## With the next scale-model edit *(the owner, 2026-11-09)*

- ~~**Reroute the Ostrukh Riba south into Lake Ostrukh.**~~ **Done in scale model 5.1 edit 4** (`tools/scale-model/edit_514.py`, 2026-11-10, re-run on the merged model 2026-11-11): a travertine sill at 2,050 m closes the flagship maar's north breach, and the river runs 262 km south into Lake Ostrukh (1,850 m), 0.9 m³/s of the model's runoff. Reed, Nazar and Mungo's plans were corrected with 5.1 edit 3 (`biomes/loom-chasms`, `biomes/godshearth`).
- **Reroute the Ostrukh Riba south into Lake Ostrukh.** The owner agreed that the Slabfields' springs and Lake Ostrukh share one aquifer, fed by the Stalker Range's snow (`biomes/slabfields/PLAN.md`). Today the river runs north from the flagship pool (2,040 m) into Region 99 and ends at 334 m, although its note says it feeds the lake (1,850 m). A southern course needs a carve about 70-80 m deep; its highest point is 2,082 m at 1588,1392. Retrace the river downhill and fix its note. The scale-model edits session (`claude/dreamy-davinci-30f3c1`, edit 5.1.1 at f1d1501cf, artifact version 92) has the details. Held for the next map edit, not done alone.
- **Reed, Nazar and Mungo:** the biome plans' coordinates for them add the canvas shift twice (Reed really stands at 1277,676). Correct the plans when the next edit lands.
- ~~**Merge `Crook / Farside / Shroudhills` & apply `Ria Valley` hydrology, `22`-Canal Continental Network, and `4` `[D]` settlement-fit edits.**~~ **Done in scale model `5.1e22` + `5.1e23`** (`tools/scale-model/edit_522_ria_hydrology.py --in-place` & `tools/scale-model/edit_523_canals_and_settlements.py --in-place`, 2026-11-23):
  - `5.1e22` (`Sphere 27` exterior): `39` sinuous dendritic Ria & Shroudhills rivers (`sin = 1.29–1.51`) with stream-power valley erosion, `x ≈ 702` `"Iron Gates"` hogback sill & `4,210 m³/s` water-gap (`Heartland` `BSk`/`Csa` rain-shadow), `Farside` `55–96 km` seaward foreland (`Farport` at `(248, 585)` `+212 m` above `(243, 586)` harbour), `Crook` `4` drowned calderas + `18` gorge rivers (`9111–9128`), and `Sphere 27` polygons/pins.
  - `5.1e23` (`DATA.canals` / `canals.json` + interactive `Canals` layer + settlement fit): `22` engineered lock, boat-lift, summit-pound & polder canals (`3,171.1 km`, `203` locks) across Eternal State (`8`), Ria Civilization (`7`), Empire of Iziz (`2`), Hykkousoi League (`2`), and Kingdom of Voth (`3`); `4` disjoint `[D]` micro-surgeries (`Almua` spit + `r863 Dip Rivrh`, `The Beacon` `+868 m` knoll, `Dalab` `Wind Bruk` delta grading, `Locus` `r_locus_delta` scarp stream); `7` `[B]`/`[D]` pin relocations; and `13` newly registered settlement pins in `60-settlements.js`. (`359` checks pass in `test_smodel.py`; the downstream pages of `biomes/firebliss`, `settlements/strongwall` & `settlements/thalaba` were left for the all-builds rebuild, dropped with the HTML retirement on 2026-12-14.)

## With the next sim work *(the owner, 2026-12-24)*

- **BF-16 (the Fourth Dynasty) and BF-17 (the Halved): their outlaw templates** (2026-12-14; folded 2026-12-28 from the dam-basin
  exiles' branch, whose camps, kit pieces and tents are in): add the `SIM.OUTLAW_TEMPLATES` rows given in
  `core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md` section 5 to `core/simulation/77-sim-6-outlaws.js` and raise `test-outlaws.js`'s
  template count. Their buildings (`kits/eternian/extra/bandits`, `kits/yonni/extra/bandits`) are not in Godot's kit packs yet.
- **A worker whose work is a clip that plays once does it once, then stands until the next task.** (Until 2026-12-28 they
  walked on the spot after it; the crowd puts whoever stands back to `idle` now, in the towns' pool too.) The five towns
  that say what somebody is at (`e["doing"]`: Battered Port, Erewhon, Esper, the isles, Loj Twenny) play such a clip again
  after 2 to 5 s. The towns that name their clips themselves do not: Skywatch (`_clip_for_citizen_activity`), Girder and
  Mav's Refuge (`_work_clip_and_prop`), Skyroost (`ROLES`), the monastery's noon drill (`attack`, `ov_monastery_sim.gd`) and
  the Thunderdome's standing fans (`STAND_CLIPS`).
  - To decide: whether they are to do likewise. The way there is `doing`: a town that writes it for whoever works gets the
    clip, the pause and what is in the hands from `activities.json`.

## With the native-crop rule *(the owner, 2026-11-12; `openworld/TRADE-SCOPE.md` section 2.5)*

- **Rework the isle demo's crops.** Under the native-crop rule cacao is the Vale's, so the Ring Isles can no longer grow
  it (indigo, annatto and tobacco stay: the isles are in their homes). Change all of it to a crop native to the isles
  (clove, coffee, kava, sugar cane) or to cacao bought in:
  - Nephtos's cacao plantings (`settlements/isle-demo/src/15-isle-tune.js:663`);
  - **Kautoa's own cacao plantation and export** (`settlements/isle-demo/PLAN.md:515`, `:990`; `README.md:174`) and the
    advantage table;
  - the cacao in the traders' buy lists (`15-isle-tune.js:335`, `:346`). The stocks proof and `test-sim.js` move on
  purpose and are re-baselined. Do it when the rule lands in `kits/crops`, not before.

## Lacquerware for Xanadu and the Eternians *(the owner, 2026-11-12; `openworld/TRADE-SCOPE.md` section 7.6)*

- **Both make lacquerware; nothing builds it yet.** It needs:
  - a lacquer source in `kits/crops`: a lacquer tree native to the Vale and to the NW lowlands, or one each; the abyss's
    `abyss-lac` is an insect lac and stays the abyss's;
  - the lacquer workshop in `kits/xanadu` and in the Eternian kit;
  - the goods row and the recipe (sap to lacquer to lacquerware) in the sim's culture tables (`core/simulation`).

  `biomes/twins/PLAN.md:90` already has Xanadui lacquerware as caravan cargo.

## Post-rebuild master direction: Godot `.exe` host, Great Biome Port & Continental Open-World Expansion *(the owner, 2026-11-29)*

1. **Packaged Godot `.exe` viewing host:** (2026-12-14: no final HTML refresh; the `.html` pages are retired as they stand, and the Godot refresh build in "Ride along with the next Godot refresh build" below replaces the all-builds rebuild) standalone `.html` viewers give way to a **single packaged Godot `.exe` viewing host** containing a unified browser/viewer for all builds.
2. **The Great Godot Biome Port (`>= Oidong / High Rift` quality):** With no all-builds rebuild to wait for (2026-12-14), port **all biomes** to native Godot 4.7.2 using Godot Forward+ features and graphical headroom to the fullest:
   - **Higher density, thicker 3D foliage (zero "stick plants"), and all plant growth stages** (seedling, sapling, juvenile, mature, ancient/emergent, snag & nurse-log deadfall), plus chunk-streaming scaffolding for cut open-world segments.
   - **Mandatory "100% Biome Features on Open-World Map" check:** **Every biome feature** (travertines, prismatic springs, geysers, fumaroles, mudpots, karst windows, lava tubes/skylights, stacks, seracs, salt polygons, thermal/bioluminescent flora, etc.) **must appear at `>= 1` appropriate locations on the open-world map** — verified by an automated feature-parity & Oidong/High-Rift quality check across all biome showcases and open-world deployments.
   - **Refresh previously ported building & object/vehicle kits** (`godot/data/kits/*.glb`, `godot/data/vehicles/*.glb`) at the same time *(character models & props are owned by the dedicated character/props session)*.
3. **Settlement porting policy & continental slice order -> One Grand Sim:**
   - **Do not port standalone settlements in isolation** unless already Godot-native (e.g. Skywatch) or on an active open-world cut; port settlements **when seated onto an open-world slice with live running simulation and economy**.
   - **Expansion sequence:** Extend **`Oidong / High Rift` -> `Xanadu`** (full Godot port + live sim/economy) -> East & North to **`Catch / Bowl`** -> **`West Rift`**, with parallel mechanics testbeds (e.g. **`Jimjam` & environs**) annealed into the contiguous world and economy as borders meet — ultimately forming **one unified Grand Simulation across the whole map**.

## Post-merge graphics expansion: build out Xanadu on the Stages 3–7 stack *(the owner, 2026-11-22; `GRAPHICS-TERRAIN-PROPOSAL.md` §12c)*

Once the other collected sessions are merged into `main` (Stage 8's all-builds rebuild was dropped with the HTML retirement, 2026-12-14), the next graphics & terrain expansion builds out **Xanadu** (`settlements/xanadu` / Erewhon, `kits/xanadu` & `XAK`, `biomes/xanadu`, `openworld/xanadu-lake-shore`, `openworld/xanadu-north-shore`, `openworld/xanadu-oidong-highrift`, `settlements/pher`, `settlements/kirstabal`) on the vertical-stack upgrades:
- **Terrain, Alpine Crags, `40 km` Horizon Light & 3D Grass (`S1`–`S5` + `alpine: 2`):** Land `core/world`'s lush `xanadu` biome style on `"relief": {"micro": 2, "alpine": 2}` (`WRELIEF` v2 Pythagorean-rotated arête peaks without negative collar moats, `WRELIEF.crags` strike/dip cliff buttresses & couloirs, and `WLAND.KINDS_V2` crest-gated `alpine`/`volcanic` `KSTACKS` gendarmes), export rugged cordillera chunks (`>= 2,400 m` relief) with `--alpine=2 --alpine-step=16`, bake `40 km` `S1` horizon & Dozier–Frew sky-visibility maps (`core/world/bake_horizon.py`), enable `S3` `32 m` sub-grid chunk normals, pack Xanadu's alpine/lake-shore/courtyard `S4` hex-tiled PBR ground `Texture2DArray`s (with `terrain.gdshader`'s unstretched `ZY`/`XY` wall-plane cliff granite, `px_3d` cliff AA, conjugate rock fractures, and `> 4,150 m` smoothed-couloir alpine snow), and tune `KratorWorldGrass` 3D grass swards across Xanadu's valleys, orchards, and lake margins.
- **Glazed Tile, Masonry & Lacquer Surfaces (`M1`–`M4`):** Apply `hemi-oct8` + `mipVariance` specular AA (`v4_arrays_two_maps` / `v2_two_maps_oct8` in Godot; `8-bit` `xy8` smooth-surface promotion + `v3` arrays on Web) to Xanadu's glazed domes, Persian/Turkish tilework, carved timber, and lacquerware so curved specular highlights show zero 6-bit banding; enable `M3` planar POM on hero ashlar/brick walls and `M4` concave cavity + base grounding.
- **Sultanate & Erewhon Interiors (`I1`–`I4`, Gate 5):** Export `interiors.json` v2 (`KROOMLIGHT.buildTable` + doorway `portals` + `vertexCornerAO`) for Erewhon and `kits/xanadu` interiors (`89y-xa-interiors.js`, `kits/interiors/sets/xanadu.js`), wire native Godot `KInteriorsLight` (`INDOOR_LAYER = 2` sun/sky mask, discrete room-table daylight/lamp bounce, room-gated `OmniLight3D` pool with 2 shadowed hero lamps, baked corner AO), and add a `xanadu` deterministic route + Gate 5 Sun-Leak Probe.

## Ride along with the next Longsong / monastery export *(the coordinator, 2026-12-04)*

- **The Great Gate's approach, clear of trees in Godot.** `settlements/longsong/src/40-ls-plan.js` now holds wild trees off
  the gate's approach out to the bridge (`P.GATE_CLEAR`, tested by `node settlements/longsong/tests/test-gate-clear.js`), but
  neither the page nor the monastery's Godot case (`godot/data/world-oidong-highrift/places/sq80bzd7ep-monastery`) is rebuilt:
  a cherry at page (8, -229), a blossom at (0, -248) and a fir at (-15, -266) still stand in the view out of the gatehouse.
  With the next export: run `python3 bake_interiors.py` in `settlements/longsong` first (`interiors-bake.json` is stale,
  kit ab5eec620ee0 against 4df77fdeb9df: a rebuild without it drops the inlined interiors), rebuild the page,
  `python3 tools/harness.py lock -- python3 openworld/oidong-highrift/tools/godot_case.py --only monastery`, then shoot
  `oidong.tscn` from the gatehouse (eye about world (89.2, 2100.1, -161.6), looking along (0.479, 0, -0.878)) and check the
  approach is clear.
- **The page is one line behind its source** (2026-12-28, the fold of 69 branches). `src/69-ls-figures.js` counts who sits
  cross-legged among those who sit (`SITS`). The page was left as it is: the cloud container has not the figures' files, and with
  the stale `interiors-bake.json` a rebuild would lose the rooms' baked light. The rebuild above brings it in.

## Open after the 2026-12-04 collected merge *(Integration 2, `claude/merge-godot-unity`; the coordinator's notes)*

- **Xanadu sphere 01: the corridor's compression is open with the owner.** xs01 runs 1:30 everywhere with Abora's 1:4 lens; whether
  the corridor stays at 1:30 or goes to about 1:40 is still the owner's call. Its baked corridor data is not committed: rebuild it
  with `bake_corridor.py --k=30`.
- **Ancient launcher: Skywatch's output under the container caps is not reviewed.** It falls from about 738 to about 490-530 goods a
  day once the caps bind. The Sim master has not reviewed that yet.
- **The Sim master's `growth.*` and mods entries are "proposed"** in the registry, not settled rulings.
- **Long-tail ferry: long robes' cloth hems splay through the hull when seated** (`claude/props-longtail-ferry-b1e094` 027ac321f,
  the bench seats). Character cloth doesn't collide with the hull; the fix belongs to `kchar_figure.gd` / `kchar_skirt.gd`.
- **`settlements/azure-dream/dist/azure-dream-west-end.html` is 14.68 MB**, 91% of its 16 MB cap: plan the split.
- **Red on main before this merge (b45aa2156), left to their owners** (test_all --no-build and the verifies, 2026-12-04):
  `kits/korona` takes no `core/tags` (baseline it as `kits/beast-riders` is, or take the module); 19 files over the ORNUM
  baseline from 11-30 to 12-02 commits; `settlements/highlands`, `reedlake` and `xanadu` drift from
  `kits/iziz-vernacular`'s `69c-vern-helpers.js` (re-vendor: the kit's vern folk strip); `openworld/ehighlands` has no
  verify.py (`tools/verify_all.json` skip or a verify); five clips in `core/audio/data/clips.json` without a URL source;
  44 `harvest.wood` words `KHAMLET.WOOD_RULES` lacks (core/hamlet, 235 pages); Longsong's interiors bake and its wood and
  brick wound inside out (same as the 12-02 verify run). Also red, from files this merge did not touch (not run on main to
  compare): `godot/tests/ehighlands_world_test.gd`, TeethUpper and TeethLower untextured (the character GLBs).

Applied with that merge (the rebuild after it left check_stale at 0): the Sim master's settled JS rulings (the ledger
9b719d949, the crime table 4459d14c1) and peer-check rulings (08d65b16c, the nine re-cut pages), the river-junction rules in
`WATER.audit` (opt-in; calibration data in `C:\Users\travi\Documents\krator-water-junctions\`), the nine linked names' renames
with the typed spellings (`core/names/audit.js --apply`), map edit 5.1e50 with Phēr re-laid at 843,1489, and the Eternian signage.

## Open after the 2026-12-07 rounds *(the integration session `claude/merge-1205` and the as-built sessions; `SWEEP-2026-12-07.md`)*

Pre-existing reds carried through every merge, each left to its owner (besides those listed for 12-04 above, still red):
- `kchar_test`: "activities: 2 of 3560 differ".
- `godot_native_kits_test`: "scyvoi defines 13 tiers (expected 12)".
- `kits/qiblai/tests/test-modular-draw.js` fails three ways (`kits/qiblai/KNOWN_ISSUES.md`); the kits/qiblai sheet's
  `qnMedPlant` "c is not defined" (89q3m) is fixed (5f35b339e, 2026-12-08).
- `kits/xanadu/tests/test-scrap-modular-draw.js` (`vBeam` not defined in 88u); `godot/tests/erewhon_test.gd`, two lake towns.
- From the as-built checks' stopped `test_all`: stale entries in the dep allowlist and its flashing-eye to longsong edge; the Godot
  copy of `peoples.json` out of step; ORNUM in umapampa and others; talovolci's card cells; FOLK_HELPER (88m); kits-manifest
  (an Eternal statue); floating kit geometry (Dalab, Highlands, iziz-ancient, talovolci, vrivolci).
- `core/region/tests/test-east-rift.js`'s four-minute limit (375 s under load; `core/region/README.md`).
- Voth left stale on purpose: its rebuilt page fails verify (`settlements/voth/KNOWN_ISSUES.md`).
- `kits/shumari --modular --inline-packs` at 22.2 MB; Marr's halls target and plain build clobber each other's record
  (each kit's `KNOWN_ISSUES.md`).

## Open after the 2026-12-08 rounds *(the as-built, Hub, edit 52, Longsong and xs01 sessions; `SWEEP-2026-12-08.md`)*

Tools:
- `tools/asbuilt`: "shell inside" insets the room's bbox, not its polygon (772 false findings on Theodiga's arc gallery; check
  Hub, Ring, Crescent, Drum, Torus); the `ancients` adapter has no stair links (every upper storey "cut off"); a `--query` mode and
  a `--diff <old findings.json>` flag (`tools/asbuilt/README.md`).
- `tools/reach.py` under-reports what `apoc_bundle.GLUE_AFTER` reaches (Hook, Screamers and Span changed unlisted).
- `tools/scale-model`: `E51.held_cells(setts)` ignores another edit's pins (`edit_551_erehwon_rivers.py:215`); test_smodel's edit-44
  checks fail for every later edit in their window until they exclude every later report's `changed_box_px` (`README.md`, Tests).
- kits/interiors: warn on a door with `swing: 'in'` and w > 2.5 m; grep the sets for full-room stairwell fixtures.
- The catalog: a lint for open `F.lathe` profiles; the Xanadu caravan tea table's kettle is still open.

Builds:
- Torus's unnamed `?` mesh about 1 m over the catwalks; Drum's tank pods (153 pieces, 29 floor findings); Strongbow's gallery and
  ring doors; arcoindian3's empty Conservatory volumes (each build's `KNOWN_ISSUES.md`).
- The Xanadu scrap set's doors through solid blocks, fixed for Theodiga only: move `settlements/theodiga/src/8ay1b-th-town-doors.js`
  into kits/xanadu and call it from every scrap proto (Scrap Xanadu, Drum's vernacular; `kits/xanadu/KNOWN_ISSUES.md`).
- Theodiga: 370 opened town doors under a `vDoorLeaf`/`xPaint`; the Long Gallery's floor, ceiling and door.
- Hub 01 / Hub 02: a GPU verify (SwiftShader only so far) and a full Ancients rebuild to clear hub01's STALE PASS.
- The half-scale Theodiga dam on edit 52's new floor in the open world: unassigned, for whoever merges `claude/map-edit-52-alph`.
- Voth (`claude/voth-asbuilt-fixes`, unpushed): the steps from the walk onto the garden band (wants the owner's look), the Palace's
  28 records with no way in, five uncut gallery doors, lintels.
- Godot furnishers copied from `XaFurnish` (Erewhon's interiors, `es_interiors`): the bed fix of eb83f32e6.

Reported red on `main` by the sessions, not checked by the sweep (no `test_all`): `tools/dep_graph.py` (an edge flashing-eye →
longsong), `check_vendor` (settlements/xanadu against 30-kit.js), `kits/interiors/tests/test-xanadu-scrap.js --xak`, `check_core_use`
(1 new), `check_source` (28 over baseline), the catalog verify's declared-size and tags (Dalab, Vrivolci, Islander, Hook fleet,
pirate, Xanadu pieces); from a skip-smudge worktree: korona core/tags, mantis/qoripata ORNUM, the `peoples.json` twin, `kit_pack`'s
Longsong sealer crash, the audio / rooms / east-rift / catch tests. For the integration session.

From the integration round (`claude/merge-1205`, 2026-12-08; reds it found on `main`'s own pages):
- **The drawn terrain stands 60 m over `WORLD.H` at Erehwon's farm-1** (site s57bkv9741, about x -693500, z -120550, on
  xanadu-oidong-highrift: `TERRAIN.heightDrawn` -447.8 against H -507.8 at the temple's door). The world camera clamps the eye to
  the drawn ground (`core/world/90-world-camera.js` `ground()`, line 42), so the temple can't be looked into and verify's
  `hamlet-rooms-lit (inside xa_temple)` fails. Check every site seated by `WORLD.H` near a scarp (edit 52's gorge). The region /
  core/world terrain's owner.
- Thalaba's `thalaba-laid` (dalab 5 against 3, from 9eab93031); xanadu FLOATING_MED 17 against 16 (88l mine works, 35ae654ee);
  Tempest 16.01 MB over its cap; shumari's `--modular --inline-packs` page over its cap; `oidong_test`'s two plant checks
  (`swap_standins` wants porting to flora sockets).
- Sphere 01's own: `xanadu_open_test -- --drawn` fails 3 (the dam's site s4zvgepuru at its carved foot -710.9 against its
  recorded ground -539.8; bridges on posts; 4-5 of 191 river samples above).
- After 9280ab8dd (stand-ins out): node tests fixed in 5bc9bf038 may show content reds once a crashing test runs again; other
  `kit_bundle` option sets may skip a hollow their fragments use (Xanadu's scrap set lacked `vnBody` until `modular or scrap`).
- `openworld/east-abyss` reads stale after merges touching core/world: its `build-inputs.json` carries a local edit no branch
  commits. Leave it out of rebuild lists.

## Open after the fold of sixty-nine branches *(2026-12-29, `claude/gallant-edison-k45tuk`; the whole list: `SWEEP-2026-12-28.md` section 4)*

What the joined tree showed and no branch had written down. "`main` too" means that `main` alone does the same.

- **Fold in Longsong's house and the black monastery together** (`claude/busy-franklin-pxu0pt`, `claude/pensive-noether-k36hkg`; the owner,
  2026-12-29), once both are finished: the house stands on 28 files of the monastery's branch.
- **Delete the folded branches from GitHub**: 63 now (`SWEEP-2026-12-28.md` section 9 has the two lines; a cloud session may not), and the six that still have a
  pull request (41, 51, 58, 61, 63, 65) when this branch is in `main`.
- **The owner's 26 review comments** on outfits, grips and capes (`core/charactermodels/data/comments.json`): most were mended on 14 December
  (`core/charactermodels/KNOWN_ISSUES.md`, "Open after the outfit review of 2026-12-14"), and the list was never emptied. Nothing is on record for Yuri's
  and Zeni's capes nor for one half of four others. `HANDOFF-GEMINI-AFTER-FOLD-2026-12-29.md`, job 3, has all 26 and the commands that shoot them; the
  owner closes them.
- **People, close to the camera.** At the end of getting up a hem jumps up to 29 cm; a long tunic flicks across the raised knee as a
  woman kneels to mend something (36 cm in one frame); now and then a sack hangs low as a porter sets off, and one over the shoulder
  lies 8 to 13 cm in the trunk; a woman held in a cage sits 2.4 cm in its floor (`ground_sitters_test`). Laying a lap costs a seated
  crowd figure up to twice the time it took (someone who talks on the ground: 67 to 125 microseconds; `CAPES.md`).
- **Skywatch: 18 of its 562 standing places lie in a table, a bench or a basin's edge** (`main` too): `sw_summit_observatory` 0 to 2,
  `sw_ceremonial_sanctuary` 3, `sw_chief_astronomer_office` 1 and 2, `sw_hillside_porter_lodge` 0 and 1, `sw_hillside_artisan_ateliers` 1,
  `sw_east_scribe_terrace` 0 and 1, `sw_historian_telegraph_atelier` 0 and 1, `sw_mesa_provisions_cellar` 0 and 1, `sw_stepwell_kund` 0 and
  1, `sw_optics_smithy` 1. Move them in the places' `spots`, as the freight vault's two were
  (`tests/skywatch_spots_test.gd` holds the list, which may only get shorter).
- **Skywatch: goods still change hands at a distance**: 13 m between the caravanserai and the second caravan, 37 m between a caravan and
  a cart (`main` too; the audit's I2).
- **Mav's Refuge: a porter walks through the air** from the lift's top to a stall, a hold or his bed, up to 320 m in a straight line
  (`main` too; `_step_porters_sim`, the `leg`). The citizens go by the walk graph (`_route_step`); the porters should.
- **Erewhon's market square is nearly empty by day** (0 to 4 people): company is kept at the nearest place with room. A matter of taste.
- **Battered Port's old cliff stair** (`bp_town.gd`) lets feet up to 17 cm into its treads.
- **Pinnacle Rock: everybody walks in a straight line**, through the mesa's rock as well (`main` too: `pr_sim_layer.gd` `_uses_routes()`
  stays false until somebody has looked its walk graph over). `town_clock_test` prints NOT CHECKED there; done when it does not.
- **`godot/walk.gd` reads the sun's height with the wrong sign** in three places (the rooms' light and twice the underwater effect; `main` too,
  noted in `RECONCILE.md` on 27 December): `KInteriorsLight.sun_up(sun)` is the right reading. Nobody has looked at it yet.
- **Caravans of three builders that stand only on the test bed** (`highlands_lowlands`, `arid_east`, `ring_sea_hyperjungle`) lay their ways in the
  station's own frame: set `own_frame = true` on their `KratorCaravanSpawner` when they go into the open world, or they walk round the world's
  origin, as those of the Twins, the Catch and the Bowl did (`tests/caravan_frame_test.gd`).
- **The arena:** as the winners walk out somebody can stand up to 0.29 m in a beast that lies dead, for three seconds. Where three or more fell in
  one heap, those who come for one may stand in another (in 5 of 24 such heaps that were tried); with five or six on the sand somebody on his way goes
  up to 0.35 m into one of them; and whoever comes in by a gate walks over one who fell in its mouth (nobody did in 96 bouts). `godot/arena/README.md`,
  "What still does not fit".
- **Thirteen regional files (twelve of animals, one of traps) keep sizes written by hand.** Everywhere else an animal's size in a fight is its whole outline as its rig is
  drawn (`d05619bda`; the rule stands at the top of `kcombat_bestiary.gd`, and `creature_fight_test` holds it). These give `KCombatBestiary._spec` a box
  of their own: `ar_fauna`, `cb_fauna`, `db_fauna`, `gc_fauna`, `gs_fauna`, `nc_fauna`, `nc_flora_and_traps`, `nw_fauna`, `ns_fauna`, `ph_fauna`,
  `rp_fauna`, `sc_fauna`, `tr_fauna`. No fight reads them yet; measure them on their rigs before one does.
- **Two bands' camps owe something by their own plans.** The Fellgangs: the Hornbairns' Neck, the Crag Drove's Notch and the field of the seven legs
  stand on made-up ground, although both gorges have been probed on the scale model, and the leader's shelter `fg-halt-chief` is drawn as a bender
  (`kits/tungang/PLAN-FELLBANDS.md`). The sea-rovers of Tei Lete: a second skiff post, and the cove drawn with the kit's own pieces instead of massing
  (`kits/islanders/PLAN-SEA-ROVERS.md`, "Owed").
- **Rivers that do not widen on their way** (`main` too; `tests/water/river_widths_test.gd` names the first four): `xd.river.9` is 21.8 m wide
  at its source and 15.6 at its mouth, `gxw.river.-18.-5.5` 29.7 and 27.7; `gxw.river.-18.-6.8` and `-18.-4.0` gain less than half a metre.
- **Ground above the water in four rivers' baked beds** (`main` too; `tests/xanadu_open_test.gd -- --drawn`): Khōpri-Tskhali at 24 of
  1,491 samples, Yan Warra 21 of 834, Phish-Mārkit's river 11 of 426, Sitār Drāi 9 of 1,526.
- **Ten of Esper's goods have no picture in the inventory** (`main` too; `tests/item_models_test.gd`): flour, fuelwood, iron, charcoal,
  tanbark, yarn, livestock, meat, tallow and bone. `prop_viewer.tscn -- --bake-gaps` draws them where the trade props are on disk; a good
  that has none then needs its row in `godot/data/items/thumb_models.json`.
- **`tests/destruct/rocket_test.gd` holds the numbers of 5 December** (`main` too): 19,173 triangles in 73 pieces for the Rustic kit's stone house. Since
  `5f83bca2f` (22 December) it has 28,320 in 79. Read them anew.
- **The Rustic pack names a texture set that does not exist** (`main` too; `tools/glb_readback.py`): `lib: "procedural/slavic"` marks ornament that is
  drawn (`kits/highlands/src/71-hl-mat.js`, `71b-hl-motif.js`). Give the check a word for that, or the ornament a set.
- **`kits/fauna/tests/test-models.js`: three fail** (`main` too): `runnerbird#0`, `dog#0` and `cat#0` lack the anchors `lead`,
  `headRoot` and `tailRoot`.
- **55 committed pages differ from `PORT-BASELINE.json`** (`main` too). They are pages of the retired HTML side.

## Open after the walking, carrying and sitting work *(2026-12-28, from `claude/focused-goodall-hhf334`, folded the same day; the owner: later)*

- **The tunics of people who sit, close to the camera**: the front flips between lying on the lap and hanging down with its
  lining out and holes in it. Seen in Girder on somebody on a bench, in `xan_m_town_tunic`; older than the branch's merges.
  It is the full step's cloth (`KCharFigure._cloth_step`), drawn only nearer than 6.5 to 10.5 m, by town, and on whoever
  talks to the player. In `ual_sit` the hem ends up folded over, 7 cm above the belt on a man and 27 cm on a woman
  (`xan_f_town_tunic`). `godot/tests/character/coat_hang_test.gd` watches who sits only from 11 m on, so it misses this: add
  that case first.
- **Skywatch has no seats.** About one in eight of those awake and in one place sits on nothing (566 of 4,737, looked at
  eight times on day 44: `write` 192, `read` 170, `sit_drink` 118, `weave` 67; 19 more sit on the floor, which is fine).
  `_clip_for_citizen_activity` (`godot/skywatch/sw_sim_layer.gd`) asks for these clips, and nothing tells the town where its
  drawn chairs, stools, benches and divans are. Register them in `godot/krator/kseats.gd` as Girder and Mav's Refuge do
  (`gi_interiors.gd`, `mr_interiors.gd`; `sw_beds.gd` does it for beds); who finds no seat does the same standing. A loom
  is not a seat (`NOT_SEAT`). Done when `godot/tests/town_seats_test.gd` covers Skywatch and frames have been looked at.
- **To look at on a machine with all the data and a GPU**: Skywatch's forecourt (the carts' textures and the town's building
  kit were missing in the cloud session), and what the new grass there costs a frame.
- **Smaller, seen on the way.** Skywatch: people who stand closer than 30 cm, mostly on `sw_forecourt_plaza` (232 pairs at a
  time, counted before the carts' change); a shopper holds a token prop, not what was bought; walkers in the outer lanes
  jump 0.76 to 1.2 m where their route doubles back; a caravan that stays at the dock has its last wagons across the way in.
  Clips: `ual_repair` slides a foot 13 to 14 cm and `idle` 9 to 10 cm; a knee comes through the long cham robe.

## Open after the 2026-12-17 sweep

- **Dinosaurs into the game** (`tools/dino_trial/TRIAL.md`): `kits/fauna` variants (raptor as `riding-raptor` or Dalab's
  `ridge-raptor`, Triceratops as `threehorn`, Parasaurolophus as `duckbill-browser`); real sizes for species with no record;
  a GLB-to-`rigd` adapter for `kfauna_lod.gd`'s `bake_rig_vat`; KMount saddle offsets measured on the rigs and a trot clip;
  graze and drink clips. Also: a folded wing on the raptor (posed clips or hand-modelled primaries), eyes per LOD if seen
  close, support loops on a hero mount's snout.
- **Dusk air**: the dust slab in `atmos_fx.gd` takes the same ambient colour after sunset as the mist (9f89f3c2c); a cooler
  dusk mist if the owner wants it; a per-valley mist floor in place of `min(ground, LAKE_Y)` (xanadu_open ~1100); show the
  owner a pre-sunrise view.
- **Third-party packs**: Rome's 43 hinge and machine clips unplayed; the decal trial (`--decals`) off by default; sci-fi
  sources A and C not taken; the Dark Isles #NoAI note and the Quaternius animals wait on the owner; `gallery_thumbs.py`
  with no `--ids` for the 18 entries without pictures.
- **Stands**: no way in from the street (`tools/check_sightlines_baseline.json`): iz_amphitheater (0 of 429), iz_alt_amphitheater
  (200 unreached), jj_amphitheater (209), abyss_amphitheater (140), post-apoc arena (101), voth_scrap_arena (64),
  xa_amphitheatre (25); blind seating: Molu-Che's council pit (41), Yonni's ring court (52: a 0.78 m parapet against a 1.2 m
  eye), the Ys amphitriton (122).
- **Streets**: 91 buildings on a road and 608 dead ends (`check_streets.py`; worst on-road erewhon and gret_ail 23 each, dead
  ends kautoa 226, valapo 85, erehwon-city 69; table in the shared notes `street-check-faults-2026-12-17.md`); the owner
  decides. The edge rule uses a hull of the buildings plus 30 m: use the build polygon where a plan has one. Skywatch, Loj
  Twenny and Xanadu's runtime-laid towns have no laid plan to check (dump `xa_furnish.gd`'s `plan_streets`).
- **Sky**: Skywatch's `sw_sky.gdshader` still leaves the clouds out of its cubemap; the overcast deck's slight blue cast
  (desaturate `Am` by 1 - type in the march); the calendar spellings differ between `core` and `godot/data/sky/sky.json`; the
  ground's cloud shadows don't know the cloud type.
- **FX**: statuses, ability effects and slashes are wired but not measured (no fight in the timed runs landed an exchange);
  parallax ice not wired (a merged `water_ice.gdshader` is the owner's call); the bought `slash_vfx` pack needs a private
  repo mounted at `godot/addons/slash_vfx` (the owner) and its files in `tools/licensed_manifest.json`; moss is off until the
  owner judges shots 49-51.
- **Fauna**: `kits/fauna/verify.py --assert` after the head pass; a solid-mode close-up audit of 15 heads; the pages that
  vendor `kits/fauna` were kept at main's (HTML retired; `reach.py` lists them); remove `kits/fauna/HANDOFF.md` once read.
- **Rocks and the furnishing index** (asset-intake): Opal Valley's and Oidong's landform sites register no gate box, so
  rocks aren't kept off the glacier tongue or the cauldron's rim; no furnisher reads `props_index.json` / `KTPProps` yet
  (hamlet_rooms and the pick-pools use baked JS layouts), and a bought container holds nothing until
  `cargo_amounts.json` names it; Rome's 43 hinge and machine clips aren't played; the "Identifier not found: Atmos" log
  when a `-s` test preloads ehighlands_open.gd or xanadu_open.gd (`krator/weather_fx.gd:54`).
- **Air**: `KratorAir.floor_near` (hosts with a stream) still takes the minimum of its samples: give it the second-lowest
  rule after checking the worlds with streams (the biome testbeds, the isle demo); the owner to judge `DUSK_HUE` and the
  65% lerp from `xanadu-before-after.png` (master's notes, dusk-mist-open-items-2026-12-17); a too-bright Catch dust
  storm at dusk is the storm's fog colour (F3, `sky.gd`'s browning), not the slab.
- **HTML pages after job A**: the voth catalog file reaches 836 pages, 77z and 78u 227
  (`side-session-notes/local_1d4ea2d9-.../job-A-arena-pages-to-rebuild.md`); unclaimed since the triage session was archived.
- **Disk**: move the master's `repoint-lfs.ps1` into `tools/`; delete the empty worktree folders
  (outfit-review-fixes-357bc7, suspicious-mcnulty-c85041).
- **The Ancient's Valley**: fold or drop `biomes/ancientsvalley/PLAN-OVERLAY-DRAFT-2026-12-15.md` (a second plan draft).
- **Skyroost** (b00d04f21, a snapshot of the asset-packs worktree's uncommitted work): farmers at table 8% of meal hours at
  the game's 20x; farmers changing plan mid-walk float (`sk_town.gd` `node_at`); parked flyers frozen (advance every beast);
  the bat cliff's sawtooth. Later Skyroost work comes over when that branch commits it.
- **Caravans and camps into the game**: pack 2's carriers (load beds, harnesses on the animal's skeleton) and camp layouts
  (`tools/pack/camp.py`) are built for the sellable pack only; the game's caravans (`_living` rigs in the station looks) do
  not use them yet.
- **Theodiga's open items**: `xnBand` over Xanadu-lineage hollow buildings; the Qiblai modular houses' triangle caps
  (`test-modular-draw.js` 13/2); a paddy drawer; `foliage.tea.clipped` (done 2026-12-23); the as-built probe's budgets
  and nightly run; `settlements/theodiga` has no build.py (check_stale NO-MANIFEST).
- **Theodiga's trails end at the head of the Silt Road**, up on the plateau, and `bake_drawn_ground.py --check` passes on it (2026-12-29). They were
  laid there on 2026-12-27 (`openworld/xanadu-sphere/trails.json`, `tools/lay_trail_lines.py`; `settlements/theodiga/world/README.md`). Gate Square,
  where they were to arrive, has lain 300 m under its rim since the town was laid again on 2026-12-17. Whether a trail should go down to it is
  the owner's to say. `test-th-town-world.js` should check the README's list of what the town's record keeps, so the next re-lay cannot
  drop a tag unseen, as this one did with `the outer kora`.
- **The Thunderdome**: measure a full house's frame again on the RTX (its crowd took about 50 ms of it; most of that was one write to
  the shared clips, gone since: `godot/arena/README.md`, "Frame cost"); `tools/kit_pack.py` drops canvas textures (post-apoc `chain`).
- **Erehwon city_block with the full lake pack**: 33 fps at noon, render CPU 16-21 ms over about 7,500 draws
  (HANDOFF-OPEN-WORLD-PERF-2026-12-14.md, its 12-17 section).

## Open after the 2026-12-16 sweep *(bandit outfits and props, kit ports, rebuild triage, water rollout, integration; `SWEEP-2026-12-16.md`)*

- **core/simulation: carts respect a warehouse's cap** (2026-12-08, from Hub 01's machines' economy). A cart picks the
  warehouse with the least of its good and unloads all of its load there, however full the warehouse is
  (`77-sim-6-economy.js` `cartStep`, phases `loading` and `toWarehouse`; `SIM.economyLand` is the same). The fix:
  - Choose only among warehouses with room for the load. If none has room, wait, and count the wait in `E.blocked`.
  - Unload only what fits. Keep the rest on the cart and send it on to the next warehouse with room.
  Hub 01 works round this with a throttle (its mines stop while its bins are over 80% full) and its own `land()`
  (`kits/ancients/targets/hub01/8aq9-hub01-sim.js`): drop both once core does it.
  Prove it:
  - Voth's stocks proof, `core/simulation/test-sim.js` and the isle demo's numbers are unchanged, unless one of them
    filled a warehouse past its cap. If so, record why.
  - `node kits/ancients/targets/hub01/test-hub01-sim.js 365` still passes.
  - Every build that takes core/simulation is rebuilt.
- `core/engine/fingerprint.json` dates from 2026-11-30 with 548 engine and kit commits since (all 9 pages differ): rewrite it in
  one commit after the next all-builds rebuild. (sweep 2026-12-16, integration)
- `skywatch_unrest_test` still fails "eases back over some days" (strike 78/100); it failed before the venue pass. The Kautoa
  audit is at 22/23 (C9 meals 6), and a headless `Parameter "t" is null` line seen after the isle fixes is not traced.
  (sweep 2026-12-16, rebuild-triage)
- Kits left unported by the kit-port session: star-arcology and forbidden-city are whole landmark sites and want Godot scene ports
  of their own, not packs; construction (KCONS) is a parametric generator; ancients-interiors, crops, guari, hill-talei and
  north-basin hold no building pieces. Optional: the Goldclaws' `lf-*`, Sea Rovers' `kr-*` and Fellgang villages' `fg-*`
  already ship inside existing packs and could be listed as filtered faction kits in the Gallery (`gallery_nav.gd`).
  (sweep 2026-12-16, kit-ports)
- The producer of the exe's frontier packs (yuni-frontier, highlands-frontier, dilihan-frontier and voth-colony's base) is not
  in krator-stage8: find it before those packs go stale, and check their UVs (voth-colony's were not in metres). (sweep
  2026-12-16, kit-ports; no `godot/data/kits` README exists, so it is listed here)
- **Code follow-ups the sweep did not touch** (owner, 2026-12-16: "add the follow-ups to todos"):
  - `tools/harness.py` docstring: `lock --help` queues for a lane; never wrap a lane job in `timeout`. (rebuild-triage)
  - `godot/tests/kmod_kits_test.gd` docstring: the filtered index check. (kit-ports)
  - `tools/kit_pack.py`: an `--audit-textures <kit>` flag mirroring `_match_family` (kit-ports' check lives only in a scratch
    folder), and `--audit-floating` skipping parts parented to an `svLeaf` door leaf (the salt-thirsters gate is flagged). (kit-ports)
  - `godot/krator/kmat.gd`: the headless comment (`vram_mode()` returns 'none' headless unless `KRATOR_VRAM` asks). (rebuild-triage)
  - `godot/krator/kit_lighting.gd` header: the indoor split and `hasMesh`. (rebuild-triage)
  - The native building kernel's header: `stack_check`. (rebuild-triage)
  - `tools/build_krator_exe.py` notes: a checkout over local edits identical to the target, and packs exported before their
    kit's last commit (compare `git log -1 -- kits/<k>` with the GLB's time). (integration)
  - `tools/modhouse/captured.json`: drop `spec` from the archmen, salt-thirsters and tin-skulls rows. (kit-ports)
  - A headless check listing registered props (`godot_native_props.json`) with no GLB. (bandit-props)
- **Bandit outfits, still open** (bandit-outfits; `core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md`):
  - the Shadow Abbot's hakama is a trouser cut: build a `divided_skirt` garment shape;
  - a female `headshots.py` pass for the 40 female W3f headgear pieces (checked in geometry previews only);
  - rank-tier prop swaps, for the props session;
  - the plan 2.2 far/mid LOD check of the leaders;
  - Ninefingers Hob needs an `mpfb_giant` Godot-native body kit;
  - a `delete_outfits` key for `patch_native_overlay`;
  - W7: applying a leader's fixed face;
  - Davo's thigh guards show through his coat at the hips while walking (the W8 coat and tasset shapes);
  - four props held by bandit tiers need their builders rerun (`rep_nauen_barge_boathook`, `scr_weighted_capture_net`,
    `xw_caltrop_bag`, `xg_toll_seal`; see ride-along step 1).
- **Water, still open** (water-rollout; `core/water/README.md`):
  - short shadow teeth under sheer brinks (the cliff top's own zigzag);
  - faint vertical lines where the Theodiga dam's west end meets the wall, in the far view;
  - the Oidong valley and walk-world rivers are not widened by flow;
  - prune old `user://water_bake` caches;
  - a stray worker task at `river_rapids_test` exit;
  - `wk_plunge` is in the world frame when `plunge_local` is false.

## Open after the prop audit *(2026-12-25, `claude/prop-audit-2d5508`; `docs/PROP-AUDIT-2026-12-22.md` has places and measures)*

- **29 stations have parts joined to nothing** (cranes, winches, presses), and the pumpjack's rods go 43 cm below ground
  (`locus_pumpjack_walking_beam_rig`). Fixes 4 to 10 of the report's table are all open.
- **Portcullis gates lift only 16 cm**, so they never open; `fg_barricade_rail_portcullis_rig` still goes through its lintel.
- **Machines built but never run**: Battered Port's cliff hoists (`bp_sim_layer.gd` `hoist_cradles()` has no caller), rigs loaded as plain meshes in
  `er_works.gd` and `qb_city.gd`, and the fixed windmills in Skywatch and Oidong.
- **35 of the 37 village house kinds have one room for all three seeds** (`core/hamlet/rooms/README.md`, known limits).
- **The crude yak is still drawn** wherever `xa_fauna.gd` is used without `use_rigs`: for example Oidong High Rift and Opal Valley.
- **`yuni_court_brass_washstand`'s mirror is an empty frame** (`kits/catalog/krator-master-furniture-yuni.js:1205`).
- **Three pages carry the old village rooms**: Longsong, oidong-highrift, xanadu-oidong-highrift.
- **Runtime loaders without mipmaps**: fauna, characters, building kits and town LODs were left out on purpose; check graphics memory before adding any.
  Characters have a switch since 2026-12-29 (`KCharFigure.mips`, off): the Black Ninth turns it on for its own people, because the Shadow Abbot's lacquer mask was a
  cloud of sparks from four metres. Its 55 male pieces: 298 MB of textures without, 398 MB with (RGB as they lie in memory), 13 and 15 ms a piece to read. No other world has been tried.
  The other half of it is the clear coat on lacquered pieces, which Godot draws as a mirror at any roughness: `KCharFigure.coat` (1; 0 in that house) for places lit by lamps.

## Open after the Black Ninth's monastery *(2026-12-29, `claude/pensive-noether-k36hkg`; `HANDOFF-GEMINI-BLACK-NINTH-2026-12-29.md`)*

- **Merged 2026-12-29, standalone.** Gemini's pass on a graphics card, the second critic and the one round of cures are done; what is left of it is in `godot/black_ninth/DELTA.md` section 6 (seven views still over 20 ms, the rest of the `"once"` boxes).
- **No plans of its storeys in the corner map**: `sanctum/tools/floor_maps.py` draws them for the Sanctum; `its_map` in `black_ninth.gd` is null until then.
- **Move the interior kit** (`godot/sanctum/sn_kit.gd`, `sn_parts.gd`, `sn_zone.gd`, `sn_light.gd`, `sn_mats.gd`, `sn_touch.gd`, `sn_things.gd`, its shaders and tools) to `godot/krator/interior/`: two houses use it now. Some sixty `preload` paths and both houses' tests;
  best when no branch is open on either.
- **Mount the compound in the open world** at the Dry Hollow (px 1038, 1552; 3,110 m), beside `godot/xanadu/xa_placed_sites_mount.gd`: the owner's to say when.
- **The Sanctum's bounced light has a white copy of every repeated part in it** (`grand-interiors`, `references/light.md`, "What stands there many times over"): `"once": true` in a box's spec cures it, room by room, each looked at both ways.
- **The order's 204 outfit pieces are in no bundle**: each checkout makes them in about three minutes (`godot/black_ninth/README.md`, "Their outfits").

## Open after the crowd-figures rounds *(2026-12-27, from `claude/wizardly-pascal-qv1kw9`, folded 2026-12-28; seen while fixing how towns' people sit, stand, walk and climb)*

**Skyroost** (`godot/skyroost/sk_town.gd`; test `godot/tests/skyroost_test.gd`). The owner asked for these on the list, 2026-12-27:
- **Walkers inside one another.** People who set off together for the same place walk the same line at the same pace: two pairs of
  grown people were seen as one body each on the hearth deck. `_route` and `_move` give nobody a side or a place in the file.
- **Lunch across from an empty place.** Whoever works too far away eats there (`LUNCH_WALK_H`), so the one across at the hearth may
  look at nobody. Seat the ones who do come across from each other.
- **No food at meals.** The diners have nothing before them or in their hands; food drawn is food held in the stores (`CARGO.md`).
- **Children at play stand apart.** The six are a sixth of the first deck from each other, facing nobody (`_work_spots`, "play": the
  facing is the place's angle on the ring, which is not a yaw). Put them in one or two groups that face each other.

**Skywatch**, noted earlier in the same rounds and not fixed:
- People slide a little when they cross the great stair; they snap round at path corners; those who stand sway without a step.
- The front porter's hands do not close on the crate. The tower and minaret ramps are up to 40 cm off what is drawn.
- Carts in the dock's eastern bays stand 11 to 12 cm in the paving, wait 3 to 5 minutes at the eastern fields when many come, and
  caravans appear and vanish in view at the north port.
- The rails run across the terrace bridges; the residence cots overlap the loft stair; the tavern's bridge passage is about 40 cm wide.

## Open after the isles' children *(2026-12-27, from `claude/gallant-edison-maoqja`, folded 2026-12-28; the owner: leave these as todos)*

- **Draw the other towns' children as children**: Loj Twenny leaves its out; Esper, the Battered Port and Skywatch have
  grown figures stand for theirs, and so have the nomads' bands (`krator/bands/band_people.gd`); Skyroost, Erewhon, Darling and
  the isles are done. Pattern: `_pool_groups` and `_hand_out`
  in `godot/isles/is_sim_layer.gd`, play in `godot/krator/kplay.gd`; `core/charactermodels/CHILDREN.md`, "In the towns".
- **Move Kautoa's gathering spots out of the buildings.** `is_sim_layer.gd` lays a square's 40 spots in a spiral with no look
  at what is there: 22% of the people on Kautoa's squares stand inside a house, a monument or its base, and 24% of its
  children at play cannot run (Valapo 3% of both). Valapo's Park 2 (`valapo.p1`) lies under the sea; nobody was seen there.
- **Look at the isles' children in a full checkout**: with the real house models, the grown Islanders' own clothes and a real
  GPU, and run `kchar_test.gd` and the drawn half of `seats_test.gd`; the cloud container had not the files for these.

## Open after the roll-up of the seated, sleeve, clip and sipping branches *(2026-12-27, from `claude/awesome-planck-yo0y5p`, folded 2026-12-28)*

- **`activities.json` names a clip `look` that no body has**: in ALARM, and in KEEP for `monk_crimson` and `monk_beacon`. The
  crowd plays the row's other clips there. Make the clip (a lookout's slow scan) or name one that is there.
- **The bandits' waterskin wants a pose of its own** (`qirba_waterskin`): it hangs from its sling, and in the lifted hand the bag
  goes through the neck.
- **Before `main`: the tests in a full checkout** (the owner, 2026-12-27: wait for them). The cloud container had not the
  children's clothes, the giant or most prop models. In this order:
  1. Copy both bodies' `anims.glb` away, then rebuild the git-ignored pieces: `append_clips.py --kinds ringsea_throne
     climb_date_palm_harvest banquet_recline_toast cflit_trench_breaststroke_glide` (`core/charactermodels/README.md`, "Files") and
     `merge_native_overlay.py --base-only` (`core/charactermodels/KNOWN_ISSUES.md`).
  2. `python tools/test_all.py --nightly --no-build`. Without `--nightly` it runs no Godot test, and with it 85 of the 540; without `--no-build`
     it rebuilds every web page first. One step fails on `main` (f044f8ed1) too: `check_budgets` (the page of `kits/shumari` is over its cap).
     Then `docs/archive/fold-tests-to-repeat-2026-12-29.txt`: the 190 that had a failing check in the cloud or were cut short.
  3. The ones that are in no list, each through a lane: `godot_native_kits_test`, `phase1_pbr_bevel_test`, `outlaw_heroes_test`,
     `chain_sway_test`, `kchar_test` (all in `godot/tests/character/`), `seats_test`, `skyroost_test`, `kyrene_people_test`. Judge a
     failure against the same test on `main`.

## Ride along with the next Godot refresh build

**The Godot refresh build** (the owner, 2026-12-14: the HTML pages are retired, and the final all-builds rebuild of every
page with them). Run it when a new core feature lands, not on a schedule. Pages are rebuilt only where an exporter loads one.
1. **Kit and prop packs:** `python tools/kit_pack.py --manifest`, then `python godot/tools/sync_core.py` (it copies
   `kits/kits-manifest.json` to `godot/data/kits/` with the other core twins), `python tools/kit_pack.py --export-glb <changed kits>`
   (into `godot/data/kits/`) and `python tools/kit_pack.py --check-manifest`; the catalog and vehicles with
   `python tools/vehicles_pack.py --export-glb catalog-props <other changed collections>` and `--manifest` (into `godot/data/vehicles/`).
   The character prop pack too: rerun every `godot/tools/godot_native_garments/*_props_native.py` builder (Python only), since
   289 of the 1,029 props registered in `godot_native_props.json` had no GLB in krator-stage8 (`core/charactermodels/KNOWN_ISSUES.md`);
   do it before the next exe build. (sweep 2026-12-16, bandit-props, bandit-outfits, integration)
2. **World and biome data:** the scale-model exports need no page: `python openworld/xanadu-sphere/tools/export_godot.py` and
   its `bake_town_table.py`, `bake_xanadu_ground.py` and `bake_biome_mask.py`; `python openworld/catch-bowl/tools/export_godot.py`,
   `openworld/ehighlands/tools/export_godot.py`, `openworld/battered-isle/tools/export_godot.py`. Three load built pages, so
   rebuild those first (`python tools/build.py <build>`): `python tools/harness.py lock -- python openworld/oidong-highrift/tools/godot_case.py`
   (`openworld/oidong-highrift`), `python godot/tools/export_biome_testbed.py --only <biomes>` (the biome builds it lists) and
   `python godot/tools/export_spike.py <cases>`.
3. **Tests and the perf gate:** `godot --headless --path godot --import` once when a new `class_name` lands;
   `python godot/tools/sync_core.py --check`, `python tools/check_godot_exports.py`, `python tools/test_all.py --nightly --no-build`
   (its Godot headless tests and export report; its page verifies may stay red on stale pages); then the open-world perf gate on
   the RTX lane, never headless: `python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_open_perf.gd -- --out=<dir>`
   (and again with `--drawn`): 50 fps (frame time p50) at every stop and hour.

Each item below says where Godot reads what it changes. Items marked *Asked the owner* wait on an answer. The entries were written for
the all-builds rebuild: where one says "the next all-builds rebuild", read this refresh build, and skip its page steps.

- **The guarded ruins' furniture into the catalog** (2026-12-15): move `kits/ancients/furniture/krator-master-furniture-ancient-ruins.js`
  (40 pieces: culture `ancient` `anr_*` and the new `delvers` `dv_*`) to `kits/catalog/`, list it in `core/catalog/files.json`, run
  `kits/catalog/verify.py --assert` on it (z-fighting, hems, families), give `delvers` an interiors chain, then drop `RUIN_FURN_FILE` and
  `ruin_furn_bundle()` from `kits/ancients/build.py` (the two ruins pages take the catalog's bundle instead). Its header says the same.
  *Godot reads it:* the catalog's pieces through `tools/vehicles_pack.py` (`catalog-props.glb`); the ruins' Godot props (`godot/data/props/ruins/`, `godot/tools/build_ancient_ruins_props.py`) are their own export.
- **BF-06's boss is "Cracked Davo"** (Travis, 2026-12-14; was "The Cracked Retort"): change `bossTitle` in `core/simulation/77-sim-6-outlaws.js` (it reaches 208 pages, so it waits for this rebuild) and the boss labels in `godot/tools/godot_native_garments/out/z_bandits_cluster2_manifest.json` (`kits/yuni/PLAN-GLASS-EATERS.md`). The plans, the scope and `core/region/data/stalker-tune.js` already say it. Bring the outlaw furniture culture in (W5 of `core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md`, 2026-12-14). It is staged in `core/camp/outlaws/staged/`, not `kits/catalog/staged/`, because even a new folder changes the `kits/catalog` listing that 166 build runs record. It has 39 pieces: 18 shared HQ pieces (`ol_*`), 6 band rows (BF-04, BF-05, BF-13, BF-14) and the Glass-Eaters' 15 (`ge_*`, now BF-06 rows of `outlaw`; their old file in `kits/yuni/furniture/` is gone). Steps:
  1. Move `krator-master-furniture-outlaw.js` into `kits/catalog/` and delete `stage-preload.js`.
  2. Add `'outlaw'` to `core/catalog/krator-furniture-core.js` (FURN_CULTURES) and to `core/tags/52-core-tags-vocab.js`.
  3. Add its script tag to the two hand-written lists in `kits/interiors/src/00-head.html` and `src-sets/00-head.html`.
  4. Add the `ol_` and `ge_` prefixes to `tools/vehicles_pack.py`'s allowlist and re-export `catalog-props.glb`.
  5. Add the interiors chains. `outlaw-interiors.js` goes to `kits/interiors/sets/outlaw.js`; then add the adapter's `band` and `materials` and the placer's `IX.pieceAllowed` line (that file's header has the exact text).
  6. Set GEMOD.interior's culture to `'outlaw-bf06'` (`kits/yuni/src/59i-yu-glasseater-record.js`, `interior()`).
  7. Move `test-outlaw-furniture.js` to `kits/catalog/tests/`, pointed at the moved file.
  8. Rebuild, then run `kits/catalog/verify.py --assert`. In the same edit give the BF-06 template its camp row and HQ (`campRow: 'glass_eaters'`, `hq: 'KCAMP.glassEaters.hq'`: `core/camp/outlaws/53-camp-glass-eaters.js`, G4).
  *Godot reads it:* the boss labels in `godot/tools/godot_native_garments/out/z_bandits_cluster2_manifest.json`, the band table in `openworld/catch-bowl/tools/export_godot.py` (`boss='The Cracked Retort'`, written into `godot/data/catch-bowl/`), and the outlaw catalog culture through `tools/vehicles_pack.py` (`catalog-props.glb`). Done 2026-12-14: `bossTitle` in core/simulation (b56a1c4a2).
- **Station strikers audited on the wrong axis** (2026-12-15, found by the bandit props session): `godot/tools/_station_joint_audit.py:251-254`
  turns `striker_z` about X and `striker_x` about Z, while `godot/krator/hero_station_rig.gd` (motion near line 4909) turns `striker_x`
  about X and `striker_z` about Z, with other amplitudes and clock. A striker that passes the audit was checked on a motion the game never
  plays. Make the audit follow the rig, then fix the same copy in `build_andaru_dzagh_kulanewa_stations.py`,
  `build_eternian_stations.py`, `build_fleetborn_stations.py` and `build_voth_arcologies_stations.py`. Then compare the other modes
  in both files, and re-audit the stations with `*Striker*`/`*Clapper*` pivots.
  *Godot reads it:* only the audit changes; stations that fail it get rebuilt GLBs under `godot/data/stations/`.
- **The Fleet-born's clicks written `!` in the shared files** (2026-12-13, Travis: "use the ! to denote clicks in both tongues"; the
  Arch Tribes' Ki-Aatzi writes its clicks `!` too). The Fleet-born's own builds, the names generator (`tools/names/crook_ria.py`), the
  lore page and the Godot Deep-Ward scenes are respelled (`cFlīt-qBōn` is now `!Flīt-!Bōn`, `cDīp-cWād` is `!Dīp-!Wād`; `c`, `q` and `x`
  before a capital all become `!`, while the implosives `ɓ` and `ɗ` keep their letters). Still in the old spelling because each reaches
  most pages: `core/tags/52-core-tags-vocab.js`, `core/catalog/krator-furniture-core.js`, `kits/catalog/krator-master-furniture-fleetborn.js`,
  `kits/interiors/src/30-programs.js`, `kits/interiors/sets/fleet-born.js`, `kits/resources/data/geology.json` and `ledger.json`,
  `core/charactermodels/data/peoples.json`, `gallery/krator-globe/globe_data.json`, `godot/tests/resources/geology.json`, `tools/scale-model/**`,
  `openworld/settlements/` source `regions.json` and `settlements.json`, the rest of `godot/data/**`, and every Fleet-born river name repo-wide
  (`cBruk`, `qRiba`, `xBrod` and the rest). Sweep them with the same rule (a boundary-checked `[cqx]` before a capitalised Fleet-born stem;
  `cDeep`, `cHold` and `cSolt` only when joined to another Fleet-born token), keep ids such as `cflit_qbon` unchanged, then rebuild.
  *Godot reads it:* `godot/data/characters/peoples.json` (the twin of `core/charactermodels/data/peoples.json`), `godot/tests/resources/geology.json` (`godot/tools/sync_core.py`) and the rest of `godot/data/**`.
- **The Yuni frontier's four families into both forks' palettes** (2026-12-09; `kits/yuni/PLAN-FRONTIER.md` section 0): move basalt,
  rammed, turf and felt from `kits/yuni/src/06-yf-families.js` into `settlements/yuni/src/05-palette.js` and Locus's fork (`PAL`, `FAMMAT`),
  add their library sets to both `materials.json` and run `tools/textures/pack.py`, then drop `06-yf-families.js` from `yunikit.FRONTIER`.
  Changes the Yuni, Locus, Mungo and Verge pages.
  *Godot reads it:* `tools/kit_pack.py` seals Locus's `05-palette.js` into the Yuni-family packs; the library sets reach Godot in their texture packs.
- **69e6 measures a planned door against the body's poly, not its storey's** (as-built session B, 2026-12-08):
  `kits/iziz-vernacular/src/69e6-vern-autobody.js` `vaPlanDoors` takes `P=b.poly`; a body whose ground storey has its own
  `levels[0].poly` (the Highlands' arcaded tenement, set back behind its arcade) reads its doors "off the footprint" and
  leaves them uncut (8 on `kits/highlands/dist/highlands.html`). Take `(b.levels&&b.levels[0]&&b.levels[0].poly)||b.poly`.
  It reaches 46 builds (`tools/reach.py`); lower `tools/asbuilt/doors_expected.json` (`highlands.html` and any other
  page whose count falls) once it is rebuilt.
  *Godot reads it:* `tools/kit_pack.py`'s Vernacular sealer: the Highlands' and the other Vernacular packs get the doors cut; `doors_expected.json` is the page side, dropped.
- **Xanadu ranges and Qiblai blocks still solid in the Godot packs** (2026-12-07; `kits/xanadu/KNOWN_ISSUES.md`, "Modular houses
  in Godot"): the caravanserai's ground storeys are 6.4 m longer a side than their inset plan (69e6 `VAUTO.match` allows 5 m)
  and its front ranges stand 1.75 m off the plan's centre, so the nine ground rooms stay in solid blocks; its drawer cuts no
  ground-floor doorway either, so making them hollow needs `xnDoorway`s under the arcade in `kits/xanadu/src/88c` (reaches
  217 pages) or the match widened in `kits/iziz-vernacular/src/69e6` (253 pages). Qiblai's `qb_gate_market`, `qb_hall_decree`
  and `qb_monastery` have rooms in solid blocks the same way. Re-export the packs and `tools/kit_rooms.py` after.
  *Godot reads it:* the kit packs in `godot/data/kits/` and `tools/kit_rooms.py`.
- **core/engine takes an interior the record carries** (owner, 2026-12-05; the Lizardmen's and the Fellgangs' modular-house
  scopes, `kits/lizardmen/PLAN-MODULAR-HOUSES.md`, `kits/tungang/PLAN-MODULAR-HOUSES.md`): one line in
  `core/engine/91i-interiors.js` so a placed record's own set item (`rec.ix`, as Xanadu's 89y takes `G.userData.xmod.interior`)
  is used before the def's fixed item. It reaches every core/engine kit, so it goes in with this rebuild, not on its own: rebuild
  those kits and run `python3 core/engine/fingerprint.py` (every page `same`).
  *Godot reads it:* `tools/kit_pack.py` seals the core/engine kits with `core/engine/91i-interiors.js`; run `core/engine/fingerprint.py` only if pages are wanted.
- **`core/names`: what the typed spellings left** (the names session's records and replacements are merged and rebuilt,
  2026-12-04). Not yet typed: the scale model's names (`tools/scale-model`, held for the map-edit session) and the letters no
  record maps (a proposal is with the owner). Held out of the apply on purpose: xs01's data and audio. `node core/names/audit.js
  --out <dir>` lists what is left.
  *Godot reads it:* `core/names/names.json` (twin in `godot/tests/names/`), xs01's data and audio.
- **Settlement interior grass, proper snow accumulation & out-of-polygon biome station relocations** (2026-11-29, owner-approved on `claude/integration-4`):
  - **Grass inside settlements where appropriate:** Ensure 3D grass (`BIO` grass / `KratorWorldGrass` / `biome_testbed_grass.gd`) populates lawns, parks, orchards, unpaved courtyards, and roadside verges inside settlements, strictly masked off paved streets, building footprints, indoor floors, and water channels.
  - **Proper surface snow accumulation:** Add dynamic/climate-driven snow accumulation on upward-facing terrain, roofs, walls, and props alongside falling snow weather particles.
  - **Migrate `tiguantin` (`1138, 858`) -> `biomes/ehighlands/stations/tiguantin/` & relocate out-of-polygon stations:** Move `biomes/nhighlands/stations/tiguantin/` (`710.2 km` SE outside `nhighlands`, `43.8 km` inside `ehighlands` on *Lesser Throne*, `18 km` ESE of `ehighlands/stations/lesser`) into `biomes/ehighlands/stations/tiguantin/` on `EHIGH` wet cloud-forest species + `throne` kin (coordinating `tube_lesser_06` skylight with `lesser` and setting `SITE.sky` to `(866, 528)`); relocate/reconcile `veiledmountains --station southvale` (`228, 948` in `SW outer wall`) and `nsemiarid --station high` (`848, 564` in `n highlands`); clean up the 5 wrong-biome `PLAN.md` specs (Tharn Tarn `1375, 1525`, Dam-Relic Strandlines `942, 452 -> 775, 424`, Crookshore/Horst-Gate in `arch`/`riavalley`, Talon Coquina-Bluff `1026, 760`); and subtract `[272, 330]` in `biomes/nhighlands/stations/{alpine,bogs,foothills,montane}` `SITE.sky`.
  *Godot reads it:* the grass is Godot's (`KratorWorldGrass`, `biome_testbed_grass.gd`); the stations reach the testbed through `godot/tools/export_biome_testbed.py`.
- **Build approved Wave 1–3 missing cultural & economic kit buildings (`KIT-RIDE-ALONG-BUILDINGS.md`)** (2026-11-28, owner-approved):
  - Build the **~118 targeted ride-along buildings** specified in `KIT-RIDE-ALONG-BUILDINGS.md` across Waves 1–3 before running the final topological rebuild:
    - **Wave 1 (Critical Continental Scope):** `dalab` (`dalab_biogel_vat`, `dalab_crucible_works`, `dalab_cryo_sanctum`, `dalab_funerary_court` + 12 `DALAB_TRADES` closures), `xanadu` (fold `extra/` first + `xa_lacquer_works`, `xa_moonglass_furnace`, `xa_paper_mill` + `XA_TRADES` closures), `yuni`/`locus`/`eastern-abyssal` (`ind_rare_earth_separator`, `ind_crucible_retort_works`, `ind_cableway_head`, `YU_TRADES`/`MUNGO_TRADES` closures, and fix `settlements/locus` `check_trades.py` failure), `highlands-republican` (`hl_rep_clockwork_optics`, `hl_rep_glassworks`, `hl_rep_nauen_boatyard`/`hl_rep_lake_quay`, 4 urban trades, `hl_rep_magistrate_gaol`), plus surgical additions to `eternian` (`et_lacquer_works`, `et_rare_earth_works`, `et_quarantine_fondaco`), `ria` (`ra_superconductor_delve`, `ra_pioneer_dynamo_lodge`, `ra_black_tally_cellar`), `iziz-vernacular` (`vern_brick_tile_kiln`, `vern_crucible_works`, `vern_cable_oil_rig`, `vern_magistrate_gaol`, `vern_clearinghouse`, `vern_funerary_columbarium`), and `voth` (`voth_crucible_kiln`, `voth_paper_mill`, `voth_artificer_vault`, `voth_magistrate_gaol`).
    - **Wave 2 (Regional Completeness):** `hykkousoi` (`YS_TRADES` + *Sideros* smelter), `zeijani` (`ZT_TRADES` + `zj_beetle_pen`), `pylon`/`talia`/`dilihan` systemic venues, `kimr` (`1 -> 7` pieces + `materials.json`), `tungang` (3 pieces), `yeti` (`YT_TRADES` + `yt_prohibition_gate` for `Whitelake`), `beast-riders` (3 Ruling pieces), `lizardmen` (`lz-calamine-foundry`).
    - **Wave 3 (Frontier/Nomad/Swamp/Pirate):** texture-split `ash-nomads`/`desert-nomads` first, then shared nomad tents (`scyvoi`/`ash-nomads`/`desert-nomads`), `dasri`/`shade` (+ `ds_jabal_mezcal_still`, `ds_salt_pan_works`), `screamers` (`scr_hypertree_rite_altar`, `scr_talk_good_lodge`, `scr_raider_barge_slip`, etc.), `reedlake`, `noahs-regret` (`nr_rum_still`), and `port` (`pk_quarantine_lock`).
  - After building, verify `python3 tools/check_trades.py --all` (`0` failures), run `python3 tools/kit_pack.py --manifest` (sync to `godot/data/kits/kits-manifest.json`), and run `python3 tools/kit_pack.py --export-glb <changed-kits> --out godot/data/kits`.
  *Godot reads it:* its own last step: `tools/kit_pack.py --manifest` and `--export-glb` into `godot/data/kits/`.
- **Promote macrotidal, floating-ward & multikit skirt-stripping extensions** (2026-11-27, Floating City V3 & Arcoforte P0–P7):
  - Fold `{stripBelowGrade: 0.045}` (`stripBelowGradeFaces` from `settlements/floating-city/src/85-fc-world-scene.js`: strips
    horizontal `max(y0,y1,y2) <= 0.045 m` foundation skirt/bottom caps that z-fight flat pontoon decks, stone dykes and plinths)
    and `maxVariants` / `v=0` prototype deduplication (`1,104 -> <= 680` draw calls at `2,630` lots) into
    `core/city/53-city-host-multikit.js` (`KCITY.flattenProto` / `KCITY.hostMultikit`).
  - Wire `core/hazard/23-core-hazard-tide.js` (`KHAZ.TIDE`, `KHAZ.STATES['KHAZ.tide']` & `'KHAZ.race'`),
    `core/city/float/{44-city-float,55-city-host-float}.js` (`KCITY.floatPose`, `KCITY.basculePose`, `KCITY.auditFloatFleet`),
    and `core/water/ext/{63-core-water-tide,63b-core-water-tide-draw}.js` (`WATER.tideBasins`) into `core/PORT.md` + `godot/tools/sync_core.py`,
    and connect `KHAZ.TIDE` to `settlements/fleetborn-cove`'s `-11 m` sill & `-6.0 m` causeway, `settlements/arcodiga`, and `settlements/hook`.
  - Guard `if (!window.onerror)` (or omit `window.onerror=`) inside `core/engine` `kit_bundle.py`, `kits/port`, `kits/ringsea`, and
    `kits/arcoforte` so multi-kit settlement builds need no `window.onerror=` regex shims (`check_assembly` `CLASH onerror`).
  - Note on `peoples.json`: `"shore_kin"` is now landed alongside `"cflit_qbon"` (`7dcd33de0`, synced to `godot/data/characters/`);
    finish `"yonni"` & `"hush_kin"` + rebuild `settlements/longsong` (5 pages) in the all-builds pass.
  - **All-builds execution order & gotchas (from 13-builder postmortem)**: (1) `git lfs pull` (`tools/lfs_needs.py --pull`) first;
    never run `port_baseline.py --write --prune` in a partially-pulled tree; (2) apply scale-model edits (`edit_528`) ->
    `tools/scale-model/model/build.py` -> `tools/scale-model/tides/bake_tides.py` -> `node godot/tools/tide_golden.js`;
    (3) build producers before consumers (`kits/crops` -> `kits/catalog` -> `kits/interiors` BEFORE `kits/ancients-interiors` ->
    `core/engine` kits + `fingerprint.py` -> `kits/ancients` targets & `kits/arcoforte` -> `biomes/*` WITH `--all` / `--station` ->
    `settlements/*` incl. `girder/build_hero.py` & `openworld/*`); (4) run `python3 tools/check_botany.py --update` after biome flora
    changes, `python3 tools/audit_port.py` after `core/` additions, `make-golden.js` + `godot/tools/sync_core.py`, and
    `godot --headless --path godot --import` once before `--script` tests when a new `class_name` (`KratorTide`) lands.
  *Godot reads it:* the tide twin (`godot/tests/water/ktide.gd`, `core/PORT.md`, `godot/tools/sync_core.py`) and `peoples.json`; the multikit skirt stripping, the `window.onerror` guards and the all-builds order are page-only, dropped.
- **Fold `core/hamlet/shorekin/26-hamlet-shorekin.js` into `core/hamlet/20-hamlet-cultures.js`** (2026-11-26, Arcoforte P4;
  `20-hamlet-cultures.js` reaches ~56 builds): register `KHAMLET.shorekinRow()` on `KHAMLET.CULTURES['shore-kin']` alongside
  `shumariRow()` (`core/hamlet/shumari/25-hamlet-shumari.js`), and fold `core/camp/fleet/58-camp-fleet.js` into `core/camp/` once
  all `core/camp` consumers rebuild together.
  *Godot reads it:* core/hamlet's villages reach Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` loads the built region page).
- **Move `core/engine/27-mat.js` fallback resets before `SV_LIB` & fold 4 new biome crop zones** (2026-11-28, Utari-Kuran / Painted Men /
  Hush-Kin wave): `core/engine/27-mat.js` currently resets `MAT.plain`, `MAT.brass`, `MAT.bone`, and `MAT.flag` after its `SV_LIB` loop
  (requiring `svLibMat(...)` re-binds in `kits/{timpar-kuran,hueru-kuran,painted-men,hush-kin,hayrant}/src/27z-*-matfix.js` so
  `kits/resources` ore veins stay textured); swap the order in `27-mat.js` during the `core/engine` `fingerprint.py` pass, fold
  `CROPS.BIOMES` entries for `veiledmountains`, `matronscoast`, `swouterwall`, and `ricochetpeaks` into `kits/crops/src/`, and add
  `"timpar_kuran"` alongside `"hush_kin"` in `core/charactermodels/data/peoples.json`.
  *Godot reads it:* `27-mat.js` through `tools/kit_pack.py`'s core/engine sealer; `kits/crops` (read by `godot/xanadu_open.gd`, `godot/oidong.gd`, `godot/krator/weather_control.gd`); `peoples.json`.
- **Sync `77-sim-6d-decrees.js`, `77-sim-6p-pilgrims.js` & NE-Rim coupled `JJ_TUNE` + `FC_TUNE` in the all-builds pass** (2026-11-28,
  Jimjam `P0`–`P5` & 27-Settlement Economy): register `core/simulation/77-sim-6d-decrees.js` (`SIM.observance`) and
  `core/simulation/77-sim-6p-pilgrims.js` (`SIM.pilgrimage`, `SIM.pilgrimMarket`) in `core/PORT.md` + `godot/tools/sync_core.py` (noting
  that both must load *after* `77-sim-7-lod.js` so `SIM.level` is wrapped, and callers must never wipe module-load `SIM.stepHooks = []`);
  re-cut `openworld/north-basin` to `Jimjam`'s Scale Model 5.1 pin `(745, 546, +486.2 m)` when `north-basin` rebuilds.
  *Godot reads it:* the sim port (`core/PORT.md`, `godot/tools/sync_core.py`) and north-basin's Godot cut.
- **Move `CROPS.BIOMES.arch` into `kits/crops/src/`** (2026-11-26, Arcoforte P3b; `kits/crops` reaches 61 builds / 150 pages): copy
  `ARCH.CROPS` (`atm: 2`, zones `coast`, `headland`, `gully`, `barrens`, `warmground`) from `biomes/arch/src/40-biome-arch-chem.js`
  into `kits/crops/src/10-crop-core.js` (`BIOMES.arch`), add `'arch'` to `home` on `taro`, `breadfruit`, `banana`, `coconut`,
  `ramie`, `rope-banana`, `pandan`, `kelp`, `kelp-ash` and `eelgrass` in `kits/crops/src/20-crop-records.js` / `22-crop-material.js`,
  and drop the runtime `ARCH.registerCrops()` shim in `biomes/arch/src/40-biome-arch-chem.js`.
  *Godot reads it:* `kits/crops` (read by `godot/xanadu_open.gd`, `godot/oidong.gd`, `godot/krator/weather_control.gd`).
- **The Iziz Vernacular's hamlet pieces into its src/** (2026-11-24, settlements/hook S5): `kits/iziz-vernacular/extra/75-vern-hamlet-extra.js`
  (`vern_shrine`, the village shrine core/hamlet's iziz row has as pending; `vern_sawpit`, the settlers' timber works) joins
  `src/72-vern-civic.js` and `src/73b-vern-works.js` and `vernacular.py`'s FILES, and `core/hamlet/21-hamlet-iziz.js` drops the shrine
  from `pending` and takes the lumber works (`vern_sawpit`) settlements/hook's `77m` row adds (`SETTLERS`). Only Hook reads the file now
  (`build.py` IZV_EXTRA). Every page that takes the Vernacular gains the two pieces.
  *Godot reads it:* `tools/kit_pack.py`'s Vernacular sealer; core/hamlet's villages reach Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` loads the built region page).
- **core/hamlet: a resource on the village point** (2026-11-24, settlements/hook KNOWN_ISSUES.md): `KHAMLET.village` faces its works from the
  point to the resource, and with the two equal the works' box is zero (later houses overlap it). Guard it in `30-hamlet-village.js`.
  *Godot reads it:* core/hamlet's villages reach Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` loads the built region page).
- **Wire the Codex sets of 2026-11-12** (the collection for main, 2026-11-22): `claude/textures-2026-11-12` put 63 sets in the library,
  none wired. Their prompts are in `core/materials/PROMPTS-archived.md` ("Delivered 2026-11-12" and "Delivered 2026-11-12 for prompts that
  lived on other branches"): High Rift's `rock.hematite.mirror`; Opal Valley's three; the Siphon Pits' three; the Rift line's five; five of
  the Tungang kit's (and the Glaziers' `cholet-front`); the Kimr's nine; the Labyrinth's flora's two; and the batch's own sections 37, 40, 41,
  43-45, 48-50 and parts of 51-52. Each build's `materials.json` slot, then `python3 tools/textures/pack.py <build>`, then judge it in
  the demo kit before it stands (memory: demo before commit); each build's KNOWN_ISSUES.md names its stand-ins.
  With them, the later deliveries, also unwired: the 2026-11-16 and 2026-11-17 batches' sets the step-4 merge found (`PROMPTS-archived.md`,
  the two "found at step 4" sections: the Xanadui fort's three, the Qiblai kit's five, the Azure Dream's three, the mined goods' three, the
  Cliff Lungs' four and the rest), and the 2026-11-23 batch's 13 (`core/materials/PLAN.md` "Delivered 2026-11-23": `kits/coyote` five,
  `kits/marr` three, `settlements/kirstabal` `wall.slate.coursed`, `kits/xanadu` 88g's two, `biomes/copperglacier` `rock.azurite`,
  `biomes/ehighlands` `card.beech.southern`).
  *Godot reads it:* the library sets reach Godot in the kit and biome packs (`tools/kit_pack.py`, `godot/tools/export_biome_testbed.py`).
- **Add `Sphere 27` (`Crook` / `Shroudhills`) biological lineages to `peoples.json`** (`2026-11-22`, `core/region/CROOK-RIA-SCOPE.md` §3.1; held here because `core/charactermodels/data/peoples.json` reaches `settlements/longsong`'s 5 pages): add `"cflit_qbon"` (*!Flīt-!Bōn* pelagic `25-min` free-dive lineage), `"yonni"` (*Sfīra-Kandētæ* reverse-dimorphic `90%`-twin Spear-Queens), and `"hush_kin"` (*Silent Vales* *Handspeak* sanctuary tribes) to `core/charactermodels/data/peoples.json`, run `node core/charactermodels/test-rig.js` and `python3 godot/tools/sync_core.py`, and rebuild `settlements/longsong` inside the all-builds pass.
  *Godot reads it:* `godot/data/characters/peoples.json` (the twin; the garment pipeline reads it).
- **Agreed 2026-11-24, source and tests first (`GODOT-LOOK-HANDOFF.md` says what this rebuild must do for it; `GODOT-LOOK-PLAN.md` section 13's table where each addition stands): the pages that take `core/engine`, `core/export`, `core/catalog` and `core/biome` are behind their sources and want this rebuild.** Built: a material's `side`, mirrored triangles, `closed`; in `core/engine` the chamfered box, out of true, a height field and the smoke and sill marks; in `core/catalog` the chamfered box and a grain axis; in `core/biome` wind stiffness and phase; each off until its `setForm()`. Still to write: baked occlusion and edge, the opening's mark, the Godot packs, an exporter that turns the forms on, and Godot's readers. The first note: eleven small export additions for the Godot look: a chamfered box on the box's own 24 vertices, three per-vertex fields (height above the plot, occlusion, edge), an opening's mark on its wall, out-of-true jitter, a furniture grain axis, wind stiffness and phase on plants, and Godot packs that keep colour and roughness; and three in the scene export that the back-face culling of 2026-11-23 turned up: a material's `side` (front, back or double), a mirrored mesh's triangles turned over when its matrix is baked, and `closed: true` on a closed solid; and one the air and the decals of 2026-11-24 need: where smoke rises and where a wall stains (a chimney's outlet, an opening's sill) as registry records. They touch `core/engine`, `core/catalog`, `core/biome`, `core/export` and `tools/textures/pack.py`, so they are cheap only inside this rebuild. The plan's steps 1 to 3 are built (its section 14.3), and 4, 6, 7 and 9, which are Godot-only (14.4); of step 5, the colour cards (P1) and the trunk's flare (P3) change the library and `core/biome` and so ride along too.
  *Godot reads it:* core/export's records and the look's readers (`godot/krator/world_import.gd`; `GODOT-LOOK-HANDOFF.md`).
- **Graphics & Terrain Stage 8 (the stack's own list; `STAGE-8/PLAN.md` supersedes it: its corrections A C4-C12, and the owner's D1 puts B1-B5/K1-K5 in their own sessions before Stage 8) (`GRAPHICS-TERRAIN-PROPOSAL.md` §11 & §12c–12d; `INTEGRATION-AND-REMAINING-SURVEY.md`, `BIOME-REBUILD-SURVEY.md`, `KIT-REBUILD-SURVEY.md`, `STAGE-5-REPORT.md`, `docs/archive/STAGE-6-7-REPORT.md`, from `claude/vertical-stack`)** — run in this exact order once the other collected sessions merge:
  1. **Turn `relief.micro: 2` and `relief.alpine: 2` on across every open-world region:** Set `"relief": {"micro": 2, "alpine": 2}` in every `openworld/*/data/region.json` (merging into existing `relief` dicts on `oidong-highrift` & `pinnacle`), re-run the world-tile stream bake, re-bake each region's `plan/sites.json` and resources, export cordillera Godot cases with `--micro=2 --alpine=2 --alpine-step=16`, and bake `40 km` `S1` horizon + sky-visibility maps (`python3 core/world/bake_horizon.py <export_dir>`) for every Godot open-world export. Verify `wrelief_test.gd` v2 goldens (`peaks2`, `crags2`, `records_alpine2`, `land_alpine2`) and `python3 tools/check_godot_exports.py`.
  2. **Roll out the Stage 5 (`M1`) engine-split material packing (`STAGE-5-REPORT.md` §4):**
     - **Godot exports (`godot/tools/export_spike.py`, `packFormat: 2`):** Emit `v4_arrays_two_maps` (`hemi-oct8` normals + `mipVariance` in `pack.json`) for multi-layer ground/town atlases and `v2_two_maps_oct8` (`library.gdshader` `use_nrc = true`, `normal_enc = 1`) for standalone kits (`-33.3%` `BC7` VRAM, `2` samplers). Never pack height into alpha on `alphaTest > 0` cut-out cards (Gate 1).
     - **Web builds (`tools/textures/pack.py`):** Keep `v1` 3-map WebPs on inline HTML pages (preserving the `16 MB` page cap), promote smooth/glazed materials (`specular >= 0.45`, `roughness < 0.35`) to `8-bit` `xy8` normals, and build `v3_arrays_three_maps` at runtime (`ISLE_ATLAS` pattern) on pages approaching the 16-sampler WebGL2 cap. Verify Gate 1 (`pack.py`) and Gate 3 (`m1_slice_test.gd` / `tools/textures/m1_slice.py --web`).
  3. **Land the shared all-biome (`B1`–`B5`, `540` pages) and all-kit (`K1`–`K5`, up to `758` pages) core upgrades (`GRAPHICS-TERRAIN-PROPOSAL.md` §12d):**
     - **All-biome (`core/biome`, `godot/shaders/foliage.gdshader` — individualized 64-biome checklist in `BIOME-REBUILD-SURVEY.md`):** `B1` normal-gated leaf backlight (`M5`); `B2` baked crown self-occlusion in `_COLOR` + `0.35 m` trunk/rock base AO (`M4`/`M5`); `B3` uniform-keyed foliage/irid-bark shader deduplication (`50–90 -> 3–6` programs); `B4` default-on `BIO.INDEX_ITEMS`, `BIO.setA2C`, station `LOD.merge`/`cull`, and `BIO.libSwap` `willReadFrequently` alpha-fringe dilation; `B5` `KDRAWN.h` audits + `S6` chromatic crease/lift/aspect tinting; plus split `.tex` sidecars on `biomes/xanadu` (`12.07 MB` inline `xanadu-floor.html`) and `10+ MB` inline biomes before `8-bit` normal promotion per `BIOME-REBUILD-SURVEY.md`.
     - **All-kit (`core/materials`, `core/engine`, `core/catalog`, `kits/interiors`, `godot/shaders/library.gdshader` — individualized per-kit checklist in `KIT-REBUILD-SURVEY.md`):** `K1` uniform-keyed `KMAT` specular/breakup/world-UV dedup + sine-free breakup hash + `pack.json` `mipVariance` specular AA (`M2`); `K2` `core/engine` plot-base AO, hero `boxBevel()`, and universal `KROOMLIGHT` (`I1`–`I4`) wired into `91i-interiors.js` & `kits/interiors`; `K3` `8-bit`/`hemi-oct8` promotion on smooth catalog families (`lacquer`, `ceramic`, `gold`, `metal`, `nacre`, `obsidian`, `tile`) + batched `0.18 m` foot-contact AO in `KF.batch`; `K4` shared `20-core-roomlight-host.js` replacing pasted `nlvTex` copies; `K5` split Godot `library.gdshader` (strictly opaque — Early-Z & vertex-only shadows) from `library_cutout.gdshader`; plus **split sidecars first** on `ash-nomads` (`95%` cap), `desert-nomads` (`98%` cap), `voth-city` (`94%` cap), `screamers` (`87%` cap), `beast-riders`, and `krator-fauna.js` (`94%` cap) per `KIT-REBUILD-SURVEY.md` & `INTEGRATION-AND-REMAINING-SURVEY.md`.
  4. **Merge, rebuild all reached pages (including non-`build_dirs()` targets) & verify nightly gates (`INTEGRATION-AND-REMAINING-SURVEY.md` Part II):** Fix `landshade.py` insulation (`--osm-json`), resolve `origin/main` scale-model conflict by renumbering branch `edit_517*.py` -> `edit_519*.py` on top of `main`'s edit-8 rasters, sweep parked items below, build producer kits (`kits/interiors` before `kits/ancients-interiors`), run `python3 tools/build.py --all` **plus** the explicit non-`build_dirs()` targets (`biomes/swhighlands --station pillars --preview span`, `core/charactermodels`, the 7 `core/*` demos, `openworld/network-proposal/testbed`, `tools/scale-model/model/build.py`, `godot/tools/sync_core.py`, and `godot/tools/export_spike.py`); verify `core/engine/fingerprint.py`, `core/furnish/fingerprint.py`, `tools/route_harness.py`, and Godot `stage7_interiors_test.gd` on `arc`/`rtx`; update `PORT-BASELINE.json` (`--write --prune`) only for verified pages; finish with `python3 tools/test_all.py --nightly` green on Web and Godot 4.7.2.
  *Godot reads it:* step 1 and step 2's Godot exports, step 3's `foliage.gdshader` and `library.gdshader` parts; the web packing, the page sidecars and step 4's page rebuild are dropped.
- **Stage 8: glaze the five pattern sheets** (the owner, 2026-11-23: "Glaze at Stage 8"; `settlements/xanadu/XS1-CLASSES.md` "Fixes after XS0"): `xMosC`, `xMosD`, `xBandC`, `xGiltC` and `xBandR` (in `kits/xanadu` and `settlements/xanadu`) stay classed flat until then. At Stage 8 lower their roughness below 0.35 (their materials or their packed roughness maps; packed means now 0.381, 0.354, 0.423, 0.558, 0.809), re-pack, rerun `python3 tools/textures/mclass.py --measure`, class them glazed in both `materials.json` (they then derive glazed and take 8-bit normals, +119 to +198 KB each), and drop their entries from `core/materials/classes/m1-classes.json` "pending" (`test-class.js` fails until both are done).
  *Godot reads it:* the classes and packed maps reach Godot in the Xanadu kit packs (M1).
- **The Xanadu kit's opt-in pieces into `src/`** (2026-11-16, `kits/xanadu/README.md` "Opt-in pieces"): `extra/88c-xa-caravanserai.js`,
  `extra/88d-xa-lakecraft.js`, `extra/88e-xa-stall.js` and `extra/88f-xa-harbour.js` (2026-11-17, Kirstabal's harbour), `extra/88l-xa-mine-works.js`
  (2026-11-23, the stamp mill and the sorting shed: `settlements/xanadu-works` takes it) into `kits/xanadu/src/`, `extra/69dz-ix-xanadu-extra.js`'s item into `kits/interiors/sets/xanadu.js`;
  the kit's sheet takes rows for them; `settlements/pher/kit.json` drops them from `"external"`. Every page of the kit (and `XAK`) changes.
  *Godot reads it:* `tools/kit_pack.py`'s Xanadu-lineage sealer (`_seal_xanadu`, Xanadu and Qiblai packs in `godot/data/kits/`).
- **The Xanadu kit's 2026-12-05 pieces into `src/`** (`kits/xanadu/README.md`, "More houses, the village's sacred pieces, the garden's
  pieces"): `extra/88m-xa-homes-shrines.js` and `extra/88n-xa-garden-pieces.js` into `kits/xanadu/src/` and `xanadu.py` FILES (out of
  `kits/xanadu/build.py` `OPTIN`); every page of the kit and `XAK` changes. Add their interior set items (`kits/interiors/sets/xanadu.js`)
  for the houses and the village temple then.
  *Godot reads it:* `tools/kit_pack.py`'s Xanadu-lineage sealer (`_seal_xanadu`, Xanadu and Qiblai packs in `godot/data/kits/`).
- **core/tags' `vessel` and `vehicle` classes** (2026-11-17, the owner: "make sure boats are properly tagged as ships, see ring sea
  vessels", "we should add a vehicle tag as well", "barges and boats need to take the vessels tag which will be fully implemented in
  next all build rebuild"; ride along by the owner's choice): `core/tags/52-core-tags-vocab.js` has them (ids
  `ves_`, `veh_`; keys `propulsion`, `hull`, `crew`, `drive`, `seats`, `fuel`; the vessels' and vehicles' types), and
  `kits/lizardmen`'s `lz-barge` (`settlements/komodo`, `settlements/basilisk/basilisk_plan.json`) already registers as
  `class: 'vessel'` (`ves_*`), but every older page
  that inlines core/tags is behind it (`tools/check_stale_baseline.json` records them). The rebuild clears them. With it: the Ring Sea
  (`kits/ringsea`, its REG already says `cls:'vessel'`), Xanadu's lake craft (`extra/88d-xa-lakecraft.js` / `88f-xa-harbour.js`),
  `core/engine`'s walkable deck/stair hooks (`36s-stair.js` / `37-wk-rec.js` for `cls === 'vessel'`), the Motor Vehicles kit and the
  Mechs register through core/tags as `vessel` and `vehicle` (the vehicles' own `class:'motor vehicle'` tag is a core/tags problem key:
  drop it for the class).
  *Godot reads it:* `tools/vehicles_pack.py` (the ringsea, motor-vehicles and mechs collections) and the kit packs.
- **The Qiblai kit's cell range and college range** (2026-11-23, `settlements/opal-ford/src/89q8-of-order-pieces.js`): `of_cell_range`
  and `of_college_range` (`_m`, `_s`) are written on the kit's contract for Ōpal-Phōrḍ's Iridescent house only; move them into
  `kits/qiblai/src/89q3-qb-sacred.js` (as `qb_cell_range`, `qb_college_range`, the keys renamed in opal-ford's `89zp` and its test)
  and rebuild every page that takes the kit (Qiblai's, Lightwall's, Ōpal-Phōrḍ's).
  *Godot reads it:* `tools/kit_pack.py`'s Xanadu-lineage sealer (`_seal_xanadu`, Xanadu and Qiblai packs in `godot/data/kits/`).
- **The Iridescent Order's five furniture pieces into the catalog** (2026-11-23, `settlements/opal-ford/iridescent/FURNITURE.md`, NEW):
  the prism stand, the moonglass screen, the colour-chart rack, the lens-grinding wheel and the Order's banner are Ōpal-Phōrḍ's own
  props (`targets/town/90s-of-interiors.js` `ofPropMesh`) until they are catalog pieces in `kits/catalog/krator-master-furniture-xanadu.js`
  (it reaches 61 builds); then the hall's programme can furnish with them and the page's props go.
  *Godot reads it:* `catalog-props.glb` (`tools/vehicles_pack.py`).
- **core/hamlet: a village whose link is on its own green** (2026-11-23, `openworld/xanadu-lake-shore`, HAMLETS-PLAN.md 3d):
  `KHAMLET.village` takes its frame from `spec.link - spec.site`; KSITES passes the site as the link, so a village laid at its site's
  own point (`near: [0, 0]`) gets a zero frame (`ux = uz = 0`), every lane collapses onto the green and its houses fail as "could not
  place: N houses", which reads like bad ground. The Lake Shore's two west villages pass `link` in their spec meanwhile. Fall back to
  `[1, 0]` when the link is nearer than the green in `core/hamlet/30-hamlet-village.js` (or in KSITES), or report it as its own error.
  *Godot reads it:* core/hamlet's villages reach Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` loads the built region page).
- **core/hamlet's Xanadu row: its fishing works** (2026-11-16, `settlements/kirstabal`): `KS_RING.fishingRow` (`src/42-ks-ring.js`) passes
  `KHAMLET.CULTURES.xanadu` with `works.fishing` (`xa_boatshed`, `xa_fish_racks`), `focusJobs.fishing` 90, `reach.fishing` 260, `landing`
  (`xa_quay`) and the racks' pending box; move them into the row itself (`core/hamlet/20-hamlet-cultures.js` reaches ten builds) and
  `kits/xanadu/src/87k-xa-lake-trades.js` into `xanadu.py` FILES (if every Xanadu page should have the lake's trades), then let
  Kirstabal pass the row by name.
  *Godot reads it:* core/hamlet's villages reach Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` loads the built region page).
- **core/hamlet's Xanadu row passed by name folds into the row** (2026-11-17, `settlements/xanadu/BUILD-OUT.md` wave 0.2):
  `core/hamlet/xanadu/23-hamlet-xanadu-row.js` (`KHAMLET.xanaduRow(opts)`: fishing as Kirstabal's `fishingRow` has it, the foci
  orchard, tea, saffron, estate, placer, pottery and quarry, the wayside shrine, the mine head, the reeling house, `shallows`, the
  `camp` overrides) folds into `20-hamlet-cultures.js` then, and the subfolder goes. This takes the fishing item above with it.
  Decide whether the shared row takes the shrine and the mine head (they move every Xanadu village: the switch with them off moves
  none, `node core/hamlet/test-hamlet-xanadu-row.js`); give `KHAMLET.census` the camp option from the row's `camp` and drop
  `openworld/oidong-highrift`'s `xanadu-camp` row (the work-camp item below). Its new keys are pending until
  `kits/xanadu/extra/88g-xa-works.js` is in the kit's `src/`.
  *Godot reads it:* core/hamlet's villages reach Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` loads the built region page).
- **core/world: fold 41t into 41** (2026-11-11, PLAN-VOTH V2): `core/world/41t-world-town-water.js` wraps WORLD's water calls
  (`lakeWater`, `riverWater`, `water`, `waterBodies`, `waterBodyAt`, `riverLines`) and `init` from outside, because 41 reaches eight
  builds. At the next all-builds rebuild, take a town's water into 41 itself: `buildTowns` reads `drawn`, `water`, `river`;
  `W.water` calls the wrapped `riverWater` (today it calls 41's local one, so 41t replaces `W.water` too); the joined river's cut
  happens in `buildChannels`. `node core/world/test-town-water.js` must pass unchanged.
  *Godot reads it:* core/world reaches Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` reads `dist/oidong-highrift.html`; the Xanadu-Oidong region's case).
- **core/water: the flow's foam without blocks** (2026-11-16, the owner: "work on blocky ripple pattern; core update will be
  applied more broadly at next all-builds rebuild"). COMMITTED on `claude/exciting-curie-1c0022` (relief P3): `drawFlow`'s
  breakup is gradient noise (`wtrBreak`, twin `WATER.breakNoise`), and the ribbon shades by the slope over 24 m (`slopeV`,
  `PRESETS.flow.slopeWin`). Rebuilt and GPU-verified so far only in the eight pages `core/world/41` reaches (the open-world
  regions, Longsong, the isle demo's two city pages); every other page that draws core/water (`tools/reach.py
  core/water/51-core-water-kinds.js`: 149 build commands) is stale until the next all-builds rebuild takes it. Port both to the
  Godot twin (`KWater.ribbon`'s slope, the breakup in its flow shader).
  *Godot reads it:* only the port to Godot's `KWater` (its ribbon's slope, the flow shader's breakup) is left; the page side is dropped.
- **core/hamlet: a work camp** (2026-11-11, the oidong-highrift region's Vein Camp; the owner: "mostly miners"). A camp's people
  are nearly all at work (no families), so `openworld/oidong-highrift/src/48-world-site.js` defines a row of its own,
  `KHAMLET.CULTURES['xanadu-camp']` (the `xanadu` row with workShare .9, household 4, a cookhouse, store and tally house for
  services). Give `KHAMLET.census` a `camp` option (or a row's `camp` overrides, taken when `spec.camp`) and pass it through
  `core/world/48s-world-sites.js` from a hamlet's spec, then drop that row. core/hamlet reaches 56 pages (`tools/reach.py`).
  The overrides exist since 2026-11-17 as `KHAMLET.xanaduRow().camp`, and `xanaduRow({camp: true})` is the row a region can pass
  today (`core/hamlet/xanadu/`; with `shrine` and `mineHead` false it lays the Vein Camp unchanged). **The census side is built,
  opt-in** (2026-11-23, `settlements/xanadu/WORKS-PLAN.md` W1): `core/hamlet/camp/26-hamlet-camp.js` wraps `KHAMLET.census` and
  `KHAMLET.village` (`spec.camp`: the row's overrides; `spec.share`: one record over several camps; a spec with neither goes to the
  old functions bit for bit), tested by `core/hamlet/test-hamlet-camp.js` (run by `test-hamlet.js`); `settlements/xanadu-works`
  takes it. At the next all-builds rebuild fold it into `30-hamlet-village.js`, pass `camp` through 48s, drop `xanadu-camp`.
  *Godot reads it:* core/hamlet's villages reach Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` loads the built region page).
- **core/world: a kit on several biome overlays** (2026-11-11, the Iziz cluster's open-world region): `core/world/41-world-fields.js`
  matches a `WORLD_KITS` entry's `overlay` to one biome name (`k.overlay===name`). Let it take a list (`Array.isArray(k.overlay)?
  k.overlay.indexOf(name)>=0:...`), then drop the shim in `openworld/iziz-cluster/src/47-world-kits.js` (`WORLD_KITS.findIndex`, which
  tries each name of a list). It moves every page that reads core/world (the isle demo's two city pages, Longsong, Pinnacle Rock and the
  open-world regions) without changing what they draw.
  *Godot reads it:* core/world reaches Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` reads `dist/oidong-highrift.html`; the Xanadu-Oidong region's case).
- **core/world: a `xanadu` style** (2026-11-11, the owner: "Xanadu should be lush where moisture allows"). `41-world-fields.js`
  `BIOME_STYLE` has no entry for the 'xanadu' overlay, so it takes `desert`: the red sandstone palette and desert shaping (terraces .75
  at 55 m steps). Add a `xanadu` style and palette (green by wetness, as `openworld/xanadu-oidong-highrift/src/43-world-xoh.js`'s
  `WORLD.ground` wrapper does now; shaping nearer `highland`), then drop that wrapper. The shaping changes `WORLD.H`, so the region's
  `plan/sites.json` re-bakes. Same reach as the item above.
  *Godot reads it:* core/world reaches Godot through the open-world exports (`openworld/oidong-highrift/tools/godot_case.py` reads `dist/oidong-highrift.html`; the Xanadu-Oidong region's case).
- **Opal Valley's strata recipes into `KSTRATA`'s own table** (2026-11-11, `biomes/opalvalley`): `opal-rhyolite` and `opal-firetuff` are
  data in `biomes/opalvalley/src/40-biome-opal-sites.js` (`OPAL_STRATA`), handed to `KSTRATA.add` by its ground; written into
  `core/terrain/35-core-strata.js`'s `RECIPES` they change every page that loads it, so they ride along. Then drop the kit's `KSTRATA.add`.
  *Godot reads it:* `core/terrain/kstrata.gd` and `golden-strata.json` (twins in `godot/tests/terrain/`), so the recipes go into both.
- **Doors and glass: what is left** (the pass of 2026-11-03/04 put every building kit on `core/door`: KDOOR records with stable ids,
  the door kinds and leaf styles, KGLASS panes over the room card, E and the tip; each kit's KNOWN_ISSUES.md has its counts).
  - ~~Verge and the isle demo take the Vernacular's openings (69e5) but host no doors: their leaves are drawn shut and never
    open (no KDOORHOST tick, no E, no walk blocks). Give each page the host (`90-core-door-host.js`, as Highlands' `95-hl-doors.js`).~~
    Done (2026-11-09): Verge (`settlements/verge/src/95-verge-doors.js`: posed, the tick, E, walk blocks; its Vernacular bodies hollow
    with the interiors on); the isle demo's city page (`settlements/isle-demo/src/63-isle-doors.js`: each near Vernacular lot's doors
    registered in the world under the lot's id, the leaves posed, the tick, E at the view's target; no walk blocks, the page has no
    core/walk, and the kit locks the doors of its solid bodies). Left: the open world's hamlets still bake their leaves shut.
  - ~~`kits/interiors`: `50-shell.js` should register its own leaves in KDOOR (a kind and style, `KDOORHOST.object` or `posed`)
    and its glass in KGLASS (`kits/ancients-interiors/src/75-ai-doors.js` matches the shell's leaves by order meanwhile), and
    `IX.walk` should register a `ROOM()` shell's floor, walls and doors in core/walk so a sheet can run `KWALK.reach`.~~
    Done (2026-11-09): `IX.walk.room`; Ancients-interiors' sheet reaches 48 of 48 rooms with the doors open, 0 shut.
  - ~~Highlands and Xanadu: every body is solid (no 69e hollow walls), so every door is locked; Roketstad's `?interiors=1`
    unlocks the doors whose sill meets a furnished room, which still open onto the box's face. Hollow walls for the furnished defs.~~
    Done (2026-11-09, with `?interiors=1`): the Vernacular's auto bodies (`kits/iziz-vernacular/src/69e6-vern-autobody.js`) draw a
    furnished def's matching blocks hollow, its doors unlocked into the rooms; Xanadu has its interior set
    (`kits/interiors/sets/xanadu.js`; the citadel's defs skipped: the citadel sessions build them); the Hall of the Republic and the Fortress
    are planned room by room (`kits/highlands/hall/`, `kits/highlands/fortress/`). What is left: the kits' KNOWN_ISSUES.md.
    Finished and verified 2026-11-10 (the audit, `verify.py --interiors`: every floor of the Hall and the Fortress reached; the
    furniture textured): what is left is in `settlements/highlands/KNOWN_ISSUES.md` and `settlements/xanadu/KNOWN_ISSUES.md`.
  - Locus with `?interiors=1`: 32 floors are reached only through a locked door (the interiors kit's entrance is not the
    building's `F.door`). **2026-11-09: tried, not fixed.** `66-locus-furnish.js` `locfDoorsIn` now also unlocks the placement's
    door nearest each planned street door, but `LDOOR.reach()` still reads 146 starts, 390 of 510 floors reached (422 with every
    door open), as before: it unlocked nothing more. Find why (the planned doors' `at` and `floors[].y` against the placement's
    KDOOR records) before trusting it (`settlements/locus/KNOWN_ISSUES.md`).
  - ~~Mav's Refuge has no core/walk: its 1,883 operable doors block nothing, and it has no reachability audit.~~ Done
    (2026-11-09): `src/83-mr-walk.js` (the units' plans in core/walk, the doors' blocks, `MRWALK.reach`); decks and bridges not yet.
    Open: the audit leaves 86 apartments' ground floors unreached, and the first walk freezes the page (KNOWN_ISSUES.md).
  - ~~Yuni: the streamed interiors' room doors are not KDOOR records, and its own leaves swing 1.4 rad, not KDOOR's 1.75.~~
    Done (2026-11-09): KDOOR records while live, pruned by id. The swing stays 1.4 rad, recorded on each record (`R.swing`) so the
    export gives what the page draws; whether to move it to 1.75 is the owner's call (`settlements/yuni/KNOWN_ISSUES.md`).
  - Beast Riders (`kits/beast-riders`): its town copies draw Girder's and Mav's leaves shut and their walls whole (fallbacks in
    their `55-arch.js` / `56-levels.js`); the faithful port bundles `54-openings.js`, the glass of `81-glow.js` and core/door.
  - ~~Detail the plain leaves lost: the ger's brass bands, the vardo's scrolls, Pylon's and Talia's pulls (a leaf style with
    hardware, or a socket on the leaf).~~ Done (2026-11-09): `KDOORLEAF` hardware styles (`banded`, `scrolled`, `+pull`, `+ring`).
  - The arcologies' painted windows (canvas glazing, Crescent, Monolith, Hill, ...) stay painted: real panes would be tens
    of thousands of instances a building.
  - ~~Godot: the exports meet new materials (`kglass:*`, `kglass:room-lit`, the leaf meshes) and KDOOR's `export()` (kinds,
    pairs, styles); the importer should take the records and build the leaves (`godot/README.md`).~~ Done (2026-11-09):
    `godot/krator/kdoor.gd`; `godot/tests/door/door_test.gd` passes on 4.7.2. The isle demo's export does not carry its doors yet.
  *Godot reads it:* the open world's hamlets' door leaves (`godot/krator/kdoor.gd`, through the world exports), the isle demo's export (no doors yet) and the Beast Riders' port; Locus, Mav's Refuge and the painted windows are page-only.
- **kits/warden-cliff's culture to `warden`** (2026-12-14; the vocabulary has had `warden` since 6b295ffa8): set `KIT.culture`
  and the tags in `kits/warden-cliff/src` (`26k-kit.js`, `46-wd-common.js`, `49-wd-alcove.js`) and the kit's `culture` in
  `tools/kit_pack.py`'s KITS from `kimr` to `warden`, then re-seal its pack and the manifest.
  *Godot reads it:* the `warden-cliff` pack's tags and `godot/data/kits/kits-manifest.json`.
- **`biomes/loom-chasms` monocline: 3 of 229 cards float** (1.31 % against the test's 1 %; `node
  biomes/loom-chasms/tests/test-loom-chasms.js`, "5ac guards pass"), red in Stage 8's test_all. Seat them, rebuild, verify.
  **Done 2026-12-15** (the owner: fix it, Godot's biome testbed loads this page): the land's noRoot checked only 4 neighbours of a riser or gully rim; the diagonals too now. 32/32 pass, page rebuilt, testbed station re-exported.
- **Execute the All-51-Settlements (`60`-Target) Rebuild & Continental-Scope Quality Pass** (`2026-11-22`, `settlements/ALL-BUILDS-REBUILD-PLAN.md`): port remaining bespoke layouts onto `WORLD.H` + `KCITY`, re-anchor stale cuts (`Erewhon` `841,1517`, `Pinnacle Rock` `1007,686`, `Longsong` `1228.88,1621.23`), apply frame turns (`Verge` `-10°`, `Ys` `-55°`, `Dalab` `+45°`, `Hook` `-9.2°`, `Dhelv` `+90°`, `Noah's Regret` `+90°`, `Ledge` `180°`), and place the locked systemic buildings (`10` Mercenary Bourses, `19` Order Chapterhouses + hidden Whisper-Cell radios + *Tzintzun*'s lab at `Voth`, Geomancer Dual HQs & `Verge` `856 m` oil cableway, Colonization Crier/`styleBooks` halls, Prohibition/Thieves' smuggling cellars, and `Rulings #1–101` workshop I/O chains).
  **The owner, 2026-12-14:** the page rebuild is dropped, the systemic buildings move to the Godot settlements. The first pass (2026-12-15) laid Queue 3's venues, two Bourses and three Chapterhouses as kit lots, each a sim place where the town has a sim: Ys 9346ee776 (customs, bonded, BT-10b cellar, Heliaia court, 4 of the 6 legations, HM-17), Kautoa/Valapo 6e53b58de (legation, kava court, HM-12, PF-01; Valapo bonded), Bè-tõ-pò d9cd1b1fd (BT-07, bonded), Qiblai 280df75c2 (court, HM-03, Two Horns bourse, caravanserai as transshipment), Strongbow f4dc6f256 (Two Horns bourse, Lip customs as a place), Gihon 46b2f559f (bonded vaults, Mint Tribunal), Lāitwāl 16d17020a (Potch customs), Erewhon 46b2f559f (bonded, Divan, envoys' legation), Phēr 1fad4c8a6 (bonded, smuggler boathouse; lots only), Mantis 83e6a8aa5 (transshipment; lot only), Girder 6a1ad727e (transshipment, treaty post), Pinnacle Rock 73d39573f and Mav's Refuge 9fe2da226 (transshipment; Free-Soil moot), Skywatch ba6e84ca4 (yak switch corral). Many are stand-in pieces (named in each commit). Still owed: the pieces with no kit yet (gaols, fondacos, lock-houses, penal sites, black-tally dens, crier halls, a Xanadu bourse, `voth_artificer_vault`), Ys's last 2 legations, The Landing's yard (no Godot host lays it), the Geomancer HQs and the Verge cableway, the workshop I/O chains, and the towns with no Godot host.
  **Built Godot-native, 2026-12-15** (the owner: build the owed buildings natively, scenes later; then: the trade buildings too): 16 packs, 219 enterable pieces in `godot/data/buildings/` (load with `KratorMultikitCity.new("res://data/buildings")`), each with `native/culture/venue/source` and `io` (ruling or `*_TRADES` row). Kernel `godot/tools/_native_building_kit.py` (436222d21, f28b37726, c05168db3); test `godot/tests/native_buildings_test.gd`; shots `godot/tools/native_buildings_shots.gd`. Packs: civic-law (6 gaols), trade-samples, civic-trade 6491e9fe7 (fondaco, quarantine lock, lock-houses, black-tally cellar, `xa_hall_bourse`, 3 crier halls, clearinghouse), civic-orders 07c80a04d (`voth_artificer_vault`, whisper cell, Keepwell and library chapterhouses, both Geomancer HQs, Ys's 3 missing legations), penal-cableway fa2f3ada0 (8 penal sites, the Verge cableway's head/tail/pylon/car), industry-furnaces 01a343e6e, industry-transport 510f97ab7, and nine trades packs (dalab-highlands 6598bb457, xanadu-misc b0f159063, yuni-yeti ca1f90edc, abyss-hykkousoi db8bf07fa, zeijani-west e2b61f3c8, nomad-tents 0551c9011, kimr-tungang-dasri f76b4e571, screamers-port 707a6ce50, reedlake-noah da6d5edaa); pieces that already existed as kit pieces were skipped (each commit names them). Each pack passes `native_buildings_test --pack=<pack>`; GPU shots inspected. Still owed: **placing them in the towns** (the scenes come later) and The Landing's yard.
  - **Native building kernel follow-ups: done 2026-12-16** (the owner: work the owed issues except placing). The test checks one pack at a time and the maps live once in the shared texDir `godot/data/buildings/tex` (fe067fa1f, 0eb5cac3d): the all-packs run is 3704 passed, 0 failed (221 pieces, 16 packs), peak 0.63 GB (was 24.7 GB). Kernel follow-up list fixed in 18dd31401, 661ad2d84, 805f4e0d4, 44fca4d92, bf435e6d9, 6af151f22 (deterministic builds, fitting floors, door steps, locked doors and upstairs walked, battered coursing/bands/shutters, flues through roofs, styles for locus/lizardmen/beast-riders/tungang/order/islanders/ria, kimr pueblo, trade-table names, lamp meshes, shots `--pack`/`_in`); packs rebuilt b0031999d, 34753e5ca, 94ed35d2c. PL-08 Shell swamp plantation and PL-10 Ria dredge barge, the lizardmen coursing, the eternian calciner flue and the Oidong copings: 2d781fdd0, f290b1f68. Leftovers fixed 2026-12-16: the `fibre.wicker` and `metal.plate.riveted.painted` library maps remade (03a6c8a40; kits and props using them change on their next export), builder-drawn fires hasMesh and the hl_rep_bakery flue (61604f2f8, packs 184521c8b), interior lamps on the indoor layer with a per-face indoor/outdoor split and door spill lights (d183fa462, 29d22313c; `tests/native_indoor_layers_test.gd`). The pack-load crash (0xC0000005 at Godot offset 0x3e86b77, the first parallel map decode/BC7 of a process) is guarded in KratorKmat.prefetch (0ab8c87e6) but not proven fixed. Headless loads no longer BC7-compress the maps (KratorKmat.vram_mode is none headless unless KRATOR_VRAM says otherwise: civic-trade's pack test 49 s to 14 s). Open: a thin dark line at pk_quarantine_lock's right wall/ceiling join inside.

### Dropped with the HTML retirement (2026-12-14)

Held only for the page rebuild, page checks or page shaders, or done already; one line each so the history stays findable
(the full entries are in git, before this commit).

- BF-11 the Black Ninth's sim template (2026-12-14): done 2026-12-14 (b56a1c4a2; `test-outlaws.js` counts 17).
- Multi-wing `core/roof` (`KROOF`) & Godot Phases 1–6 shipped (2026-12-13): shipped 2026-12-13 with its Godot packs; only the HTML rebuild was left.
- The Archmen culture in the tags vocabulary (2026-12-13): done 2026-12-14 (6b295ffa8; `53z-am-vocab.js` gone).
- A neutral interiors flag for the kit sheets (2026-12-10): kit-sheet pages only.
- The Vernacular's merchant tower and shrines' rooms into `kits/interiors/sets/iziz.js` (2026-12-10): interiors sets reach Godot packs only for Zeijani (`tools/kit_pack.py` `interiors`); page-only.
- A baked box townsfolk left in Nulab: a settlement page's builder.
- The haze sky's black band under the horizon: page sky shaders.
- The vassal palaces' interior sets: page staleness; the four bath pieces are in the catalog and reach Godot with the refresh build's `catalog-props` export (`tools/vehicles_pack.py`).
- core/simulation: carts respect a warehouse's cap (2026-12-08): the JS sim's runtime; Godot's town sim (`godot/krator/sim/town/`) keeps its own bounded stores.
- A `warden` culture in core/tags (2026-12-05): the vocabulary part done 2026-12-14 (6b295ffa8); the kit's own culture is an item above.
- An `oidong` culture in core/tags (2026-12-07): done 2026-12-14 (6b295ffa8; 61 cultures, digest 673c5067, 94h's mapping gone).
- The survey checks' ratchet: 111 pages (2026-12-03): page checks.
- `check_cells.py --strict` cannot replace its ratchet yet (2026-12-02): page texture lint.
- MINSET on every page: 55 builds miss `core/biome/31b-core-leafset.js` or `34-core-impostor.js`: page assembly lint.
- `kits/crops`: rebuild the 32 builds the frankincense record reaches that were left (2026-11-30): page rebuilds.
- Refresh downstream `.html` pages & `PORT-BASELINE.json` for upstream kit/core/world fixes from `catch-bowl-gpu` & `pinnacle-corridors`: page refresh; its kit re-export is the refresh build's first step.
- Fold `KGROUND` pack-sampling registration, headless `30-core-foliage.js` texture fallbacks & `KFRONTIER.SPECIES_META` in the all-builds pass: page runtime and node-test plumbing.
- The skylight recaptures at once on a clock jump (2026-11-25): page runtime.
- The Throne's row's terrain, what is left: biome page work (the Throne's Godot biome is native); the glacier's `levelAt` line is guarded, a no-op since core's ext/54 has one.
- The lake towns' room sets into kits/interiors (2026-11-23): interiors sets, page-only (Godot's lake towns furnish themselves).
- The countryside sample to the other Xanadu regions (2026-11-23): page regions; the Xanadu sphere's towns are baked for Godot by `openworld/xanadu-sphere/tools/bake_town_table.py`.
- The balanced basket into Voth, Mungo and Dhelv: page rebuilds.
- Wire multi-kit fragments & sidecars into settlement & regional builds (2026-11-22): page build lists.
- The Orders' catalog pieces and kits/qiblai's interiors options (2026-11-23): page staleness; the catalog pieces reach Godot with the refresh build's `catalog-props` export (`tools/vehicles_pack.py`).
- core/terrain's ground shader under an environment map (2026-11-17): page shader.
- The catalog's hem rule and decal pictures: the rule is in core/catalog (`FURN_HEM`), so the refresh build's catalog export takes it; the page rebuild, fingerprints and decal packing were page-only.
- Eleven Xanadu furniture pieces for the Order of the Beacon (2026-11-23): page staleness; the catalog pieces reach Godot with the refresh build's `catalog-props` export (`tools/vehicles_pack.py`).
- Stage 8: switch the per-page packs on (2026-11-23): page packs.
- Register the `coyote` culture (2026-11-16): done in Stage 8 (`CULTURE_NAMES` and `FURN_CULTURES` both have it).
- The lake's trades' interior set (2026-11-16): interiors sets, page-only.
- Any new file in `tools/` stales eight builds: page staleness.
- Switch on checks 22-31 everywhere: page checks.
- The owed fixes the survey found (2026-11-11): page shaders and in-page audits.
- core/host's walker and pick underground (2026-11-15): page host.
- The foliage guards' gaps closed: page checks.
- Fewer shader programs: key a hook's program on what its text holds, and pass its numbers as uniforms: page WebGL programs.
- core/tags: the culture `qiblai` (2026-11-11): done in Stage 8 D14.
- `BIO.attachAudit` measures a thin instanced item at points, not to its segment (2026-11-11): page check.
- core/tags: the culture `kimr` (2026-11-11): done in Stage 8 D14 (the kit's own lines are gone).
- The culture id `glazier` into the core vocabulary (2026-11-16): done in Stage 8 D14 (`core/tags/glazier/` is gone).
- Owed from the merge of `ccr-a96f22b6-0hy616` into main (2026-11-18): page lints.
- `kits/fauna/krator-fauna-xeno.js` line 26: `o.stock || 1`: done (`o.stock == null ? 1 : o.stock`).
- Rebuild `settlements/longsong` (2026-11-16): page rebuild.
- core/atmos: a mist colour of its own (2026-11-11): page fog shader.
- kits/fauna: the Köppen vocabulary lacks Cwb and Dsc (2026-11-11): done in Stage 8 B9.
- core/water: the ice record has no `levelAt` (2026-11-16): done in Stage 8 B5 (`core/water/ext/54`).
- `KSHADOW.units` counts what the GPU links (2026-11-09): page shadows.
- Backport the succulent columns' quality pass: done 2026-11-09.
- Timed node tests red under load (Stage 8's test_all): JS tests only; the owner, 2026-12-14: fix only what makes Godot run better or faster, so skipped.
- Taken by the second integration pass (2026-11-10 and 11; HANDOFF-REBUILD.md): history, rebuilt then.

## With the final biome rebuild *(the owner, 2026-10-26)*
- **Place the garrison's arms** (the owner, 2026-10-22: not before a round that rebuilds the builds anyway, such as
  placing towns in the open world or adding a new core module). `kits/catalog/krator-master-furniture-arms.js` gives all
  30 catalog cultures a weapon rack (`<prefix>_<tier>_weapon_rack`, wall) and an armour stand (`_armour_stand`, floor)
  for `armoury`, `barracks`, `guardroom` and `watch` rooms (`kits/catalog/README.md`, "The garrison's arms"); no build
  bundles them yet. Per build: add `'arms'` to its `FURN_CULTURES` (the list it passes to `furniture_bundle.bundle`), then
  place the pair in its military rooms: the interiors sets' `armoury` rooms (`kits/interiors/sets/highlands.js`,
  `iziz.js`), Zeijani's `guardroom` program (`sets/zeijani.js` asks for types `rack`/`weapon`, so it finds them once
  bundled), the Iziz palace (`pal_armoury`, `pal_guard`), the Eternian fort's armoury and barracks
  (`kits/eternian/src/61-et-defence.js` draws its glaive racks as geometry; the Eternians' armour stand is in the file),
  and each settlement's barracks, gatehouses, forts and war camps in its furnish lists. Rebuild each page, run its
  `verify.py --assert`, then `tools/port_baseline.py`.

- **Real doors and glass across the kits** (the owner, 2026-10-20; for the next wide sweep over the building kits).
  Iziz's `settlements/iziz/src/69e5-iziz-openings.js` (2026-10-19) wraps the Vernacular's `vnDoor`, `vnWin` and `vnStrip`:
  a shut leaf registered in `IZDOOR` instead of a dark recess, see-through glass instead of an opaque plate, and the
  `vnPlate`, `vnHole`, `vnOpening` and `IZ_ROOMC` the vernacular fragments now call. Where it stands:
  - Iziz, Pylon and Talia build on Iziz's own fragment order (`--kit`), so they take 69e5 and `95j-iziz-doors.js`
    (walk blocks for shut leaves, the E key in `99-start.js`). Talia's branch (`claude/vassal-kits`) predates 69e5:
    rebuild and verify Talia when it merges main.
  - Verge (`build.py` `izv_files`, 2026-10-20) and the isle demo (`bundles.py` `izv_files`, c135f802a) take 69e5 only:
    their doors are drawn shut and never open, and a shut leaf blocks no walker. Ys vendors pre-69e5 copies of 70 and 71
    and takes none of it.
  - The kits' own doorway shapes cut a hole (`vnHole`) but hang no leaf: Pylon's `pylDoorway` (`69q-pyl-helpers.js`),
    Talia's arches (`69u-tal-helpers.js`). Give them a leaf in `IZDOOR`.
  - The other building kits (Ancients, Islanders, Lizardmen, the nomads, Scyvoi, Zeijani, Eternian ...) still draw
    doorways as dark voids and windows as opaque plates. Take them onto the door module below, not onto 69e5's wrappers.

Work parked for the coming rebuild of every biome kit: do it there, rebuild each page once, rewrite each baseline once and on
purpose. Take an item out when it is done.

- **Rebuild the old fungoid flora on `BIO.fung`** (the owner, 2026-10-26). `core/biome/33-core-fungoid.js` (planned in
  `biomes/outlands/PLAN.md` section 12, C2: `cap`, `bracket`, `bladder`, `pod`, `stalk`, `fringe`, `comb`, `tube`, `crust`)
  replaces the copies each kit carries: `bracket()` in the swbay, nwbay, rift and hyperjungle `65-*-dress.js`; the Throne's
  `cap`, `capTube` (`throne/src/55-biome-throne-trees.js`) and `bladders` (its floor file); swbay's `capTop`
  (`swbay/src/55-biome-swbay-trees.js`); nhighlands' `mushrooms`/`discStalks`; the `crust` in ebadlands and ringisles; the
  hyperjungle's `fungi`; the `stalk` in rift and xanadu trees. Each kit switches to the core parts, its own copy goes, and
  its page is checked by eye against the old one before the baseline is rewritten (the shapes will move a little). Needs
  the fragment built first (the Outlands' phase O3); the kits that read those fragments in place (Korona's stations, the
  Throne's) follow automatically.
  **2026-10-26:** the fragment is written (`core/biome/33-core-fungoid.js`, `test-fungoid.js`, core/biome README "Fungoid parts")
  and nhighlands' mushroom and disc stalk are on it; the rest of the list is still to switch. **2026-10-27:** nwbay's bracket is
  on `BIO.fung.bracket` (its page only, `?fung=0` the old dome; `biomes/nwbay/PLAN.md`). **2026-10-27:** swbay's mushroom, parasol, bracket and the cap-tree's `capTop` are on `BIO.fung` (its page only, `?fung=0`; `biomes/swbay/PLAN.md`). **2026-11-02:** ebadlands' dressing crusts are on `BIO.fung.crust` (its pages, `?fung=0`; `biomes/ebadlands/PLAN-STATIONS.md`).

## Port: next *(the ordered critical path; GODOT-PLAN.md, amended 2026-10-02)*

The one ordered list of Godot port work. The plans hold the why: `GODOT-PLAN.md` (phases, rules, milestones),
`biomes/WORLD.md` (the biome order), `core/materials/PLAN.md` (the library), `core/simulation/PLAN.md` (the sim),
`settlements/ys/GODOT.md` (Ys). When one of them changes the order, change it here in the same commit.

1. **DONE 2026-10-02:** the audit tool sees the shared exporters; Iziz's and Dalab's city build passes retagged;
   the minimap split into data and host (port lint 16 warnings to 2); the Voth lineage in the hash baseline;
   `core/rand` with golden vectors and its GDScript twin; Ys's city takes it.
2. **The Godot spike** (GODOT-PLAN.md Phase 7, "The spike"). **Underway 2026-10-05:** `godot/` holds the project,
   five exports (hyperjungle and rift tiles, Girder and Iziz as glTF, Iziz's atmosphere, Yuni's records) and their
   importers; `krand_test.gd` passes in Godot 4.5; the first gap list is in GODOT-PLAN.md ("The spike: first findings").
   Open: the look on Travis's machine in Forward+ (`godot/CHECKLIST.md`), the editor's glTF import, and the route
   Travis's friend used for the Voth kit (ask what it was).
3. **The Ancients re-vendor session** (`settlements/iziz/KNOWN_ISSUES.md`): Ancients to Iziz to Highlands to Xanadu
   and Reed Lake, and Jimjam, with `--assert`, screenshots and a new baseline. It gates Iziz's audit and its
   material work (M5).
   **DONE 2026-10-13** (on `full-refactor`). The Ancients fragments were already current down the chain (the 2026-10-06
   re-vendor holds: Iziz 35, Highlands 13, Jimjam all match); the session cleared the chain's other drift, each copy's
   diff read: Iziz's four `core/biome` copies were only behind (re-vendored, `--vendor-bio`); Xanadu's and Reed Lake's
   `91-probe.js` were behind Highlands (re-vendored; the new line is inert without `HLF`); Highlands' `91-probe.js` and
   Reed Lake's `73-hl-carve.js` (pre-catalog furniture; Reed Lake has no `FURNISH`) are kept on purpose and named in a
   new `ADAPTED` set in their build.py. Nothing was fixed upstream in `kits/ancients`. `verify --assert` before and
   after: identical on Iziz's city, Xanadu, Erewhon and Reed Lake (each build's KNOWN_ISSUES.md); Iziz's verify.py runs
   again (stage 0b had taken its `GL_ERR`). Every chain build's `--vendor-check` shows only recorded ADAPTED drift.
   Open: the baseline rewrite for the five changed pages (Iziz's `iziz.html`, Xanadu's `xanadu.html` and `erewhon.html`,
   Reed Lake's two) when the pages are committed; the composing `useGroupXF` (Iziz's 69c) is still not in
   `kits/ancients`' 50-registry.js (Jimjam's open item); Dalab and Ys, outside this chain, keep their non-Ancients drift.
4. **The scoped hand pass** (GODOT-PLAN.md 3.3). **DONE 2026-10-03: the ten biome kits** (tags, split notes, Notes paragraphs; `BIO.download()` split into `core/biome/43-core-export-host.js`, port lint 2 warnings to 1), **and Girder and Voth** (their `PORT.md`: tags and notes for every fragment over 10 KB, split notes, the Notes paragraph of PRNG, noise, `terrainH` and palette copies). **Iziz DONE 2026-10-05** (its `PORT.md`: tags corrected by reading the code, split notes on 90a, 90b, 90c, 85 and the mask readers, the own-copies Notes; Voth's `68-props.js` split note added). Still to do: Ys. Other builds
   keep provisional tags until a port session touches them.
5. **The biome reseeding event** (biomes/WORLD.md, Order 6): `KRAND` hash and noise, cell seeding, level-free
   records and a baked heightmap in one change, one screenshot set, one baseline rewrite. Brings `core/terrain`'s
   field with one kit as its first consumer. Needs the spike's findings on terrain.
6. **Ys's P3 placement pass** on `KRAND` (settlements/ys/GODOT.md item 4), as two data passes and one draw pass. **First pass
   DONE 2026-10-05** (`88-city-place.js` records, `88b-city-draw.js`): open are the bridge graph, the host types and the
   foreign sets (settlements/ys/KNOWN_ISSUES.md). ~~The Ancients chain re-vendored into Ys~~: **done 2026-11-09**, Ys reads
   the chain in place (every vendored fragment but its 18 adapted copies, with the Vernacular's 69e5, the Highlands kit's
   71c and core/door; settlements/ys/KNOWN_ISSUES.md).
7. **The Girder pilot** (core/materials/PLAN.md). **Material half DONE 2026-10-03:** `core/materials/record/` (`KMAT`,
   `TEX.def`, adapters), `tools/textures/pack.py`, Girder on the library (`?mat=proc` for the old look). Open: the
   four texture gaps (leafy, web, ghostwood, prism gum) and the owner's look review. **Iziz, the second pilot, DONE 2026-10-13**
   (its city materials on the library, every KMAT record naming its hook; two gaps with prompts: `settlements/iziz/KNOWN_ISSUES.md`). **`core/furnish` DONE 2026-10-05:**
   Girder, Mav's Refuge, Locus, Highlands and Post-Apoc place through it, fingerprints unchanged (`core/furnish/README.md`).
   **`core/tags` steps 1 and 2 DONE 2026-10-05:** the registry, vocabulary, label, node test and uid twin; Yuni on it,
   its records arriving in Godot as node metadata (`core/tags/README.md`). Steps 3 and 4 DONE the same day: core/furnish's five
   builds register their furniture (fingerprints unchanged); Iziz's `REG` and Voth's `PLACED` are read in. Next: the biome kits, with the
   reseeding event (`core/tags/PROPOSAL.md`).
8. **`core/mask` DONE 2026-10-05** (Iziz, Dalab, Erewhon, Roketstad place from it; Voth since 2026-10-08; `core/mask/README.md`). Next: Iziz's export
   on the `KRATOR_EXPORT` shape (M5). **M5 DONE 2026-10-13** (`core/export/README.md`, "Iziz"; `godot/tests/export/iziz_test.gd`).
9. **The host shell, narrowed**: the biome kits and one settlement per lineage; the rest when next touched.

**Normal maps after the JPEG switch** *(found 2026-10-06; off the critical path, nothing is broken today)*. The library's
normal maps became `normal.jpg` (JPEG q95, 4:4:4) in `9b46d9e`. Godot does not read the library yet: `godot/krator/kmat.gd`
loads each build's `tex/` pack, which is WebP. What is left:
- **40 sets still on `normal.png`**: the ones added on main after the switch (the eastern badlands' and Ys's sets among them;
  `git grep -l '"normalMap": "normal.png"' -- 'core/materials/**/meta.json'`). Convert them the same way (Pillow,
  `quality=95, subsampling=0`) and point their `meta.json` at `normal.jpg`, so the library has one format.
- **`kmat.gd`'s `_tex()` reads only WebP and PNG** (`load_png_from_buffer` for anything not `.webp`). Add a
  `load_jpg_from_buffer` branch before Godot reads library sets directly, as `GODOT-PLAN.md` plans.
- **Packed normals are lossy WebP, which is always 4:2:0** (`tools/textures/pack.py`, `webp(..., 92, 'RGB')`): X and Y
  live in red and green, so the pack halves their resolution, a bigger loss than the JPEG switch avoided. Write packed
  normals as lossless WebP or PNG.
- **Re-packing moves the baseline.** A build that re-runs `pack.py` on a converted set gets very slightly different
  normals (decoded from the JPEG), so its `PORT-BASELINE.json` hash changes with nothing to see. Re-pack Girder, Iziz,
  Ys, Yuni, Mechs and Motor Vehicles in one change with one baseline rewrite, after the packed-normal format above.
- `core/materials/record/23-mat-record.js:59` still names `normal.png` in its convention string; change it in that
  same change, since it alters Girder's built page.

## Features

- **Open-world terrain: terraces only where they belong, roughness that follows the ground** *(the owner, 2026-11-12:
  "a lot of the terrain seems to follow simple contour lines and produces a terracing effect we don't usually want";
  parked for later)*. The cause is not mainly the scale model's 2 km pixels but the mesa pass in
  `core/world/41-world-fields.js` `H()` (the `S.terr` block, about line 326): it snaps the height to fixed 30-80 m steps
  at 25-75 % strength in the desert, badland, korona, savanna, highland, dryland and abyss styles wherever the relief is
  40-4,200 m, so every hillside there gets flat treads along its contours. The plan:
  - terraces only on bare, flat-bedded rock: gate the pass by a rock or strata mask (the style's `rock`, `KSTRATA` where a
    region has it) times patch noise, and let each step's level wander with position so treads do not follow contours;
  - roughness that answers slope, rock and drainage: stronger on steep and rocky ground, ridged erosion detail running
    downslope (rills down a face, not round bumps), calm on floodplains and farmland; every wavelength under 2 km, so the
    scale model cannot see it (the `rough` passes at 420, 90 and 13 m read only the style and the local relief today);
  - the scale model's own staircases are the other half, already built: `WSMOOTH` (`core/world/40-world-smooth.js`) on
    `claude/exciting-curie-1c0022`, opt-in per region (Pinnacle and Oidong-High Rift so far). It changes the river carve
    in `41`, not `H()`'s detail lines, so the two merge cleanly; turn it on for the other regions once it is merged;
  - a node test with a negative (a contour-terraced slope fails it), then rebuild and GPU-verify every page `41` reaches
    (`python3 tools/reach.py core/world/41-world-fields.js`: the open-world regions, Longsong, Pinnacle Rock, the
    isle-demo settlement pages).
- **Revisit taxes when the economy is more fleshed out** *(the owner, 2026-11-03)*. For now money is taxed only by an
  excise on imports and exports (core/simulation/PLAN-MONEY.md, M5). Wage, sales, land or poll taxes, tolls on the roads
  and harbour dues wait until wages, prices and the player's towns run: decide then which each nation levies, and who
  the taxes pay (soldiers, officials, the watch). The tribute player settlements owe a nation (same plan) is separate.
- **DONE (first batch): `core/minimap/88-core-minimap.js` (`KMAP`), in Voth.** **Minimap** *(Menagerie: `src/moria/walk.js:130-149`)* **[G data]**. A 2D canvas panel, drawn from data
  rather than from the rendered scene. A base layer is painted once into an offscreen canvas: every walkable
  floor, sorted by height so upper levels cover lower, coloured by level, with labels. Each update (at most
  4 Hz, only while the panel is open) copies the base layer and draws the viewer's dot and view wedge.
  Hovering names the floor under the pointer; clicking walks there.
  - For Krator: a shared `core/` fragment that paints from each build's `PLACED` list (footprint, rotation,
    tag) plus hill shading sampled from `terrainH()`, and water. Colour by tag, click to fly or walk.
    Start with Voth, whose `PLACED` list is already exposed (`settlements/voth/src/85-probe.js:73`).
  - Godot: the same records drawn in a `Control._draw()`, almost line for line. Better still, bake the base
    layer to a PNG at export time and ship it with the tile.
  - Optional: a one-time overhead orthographic bake to a texture as the background, for the painted look.
    Hide the sky, fog and inspector helpers during the bake.

## Viewers, interaction and effects *(the owner, 2026-10-07; raised during the Zeijani kit, not started)*

- ~~**Doors that open.**~~ Done (2026-11-03/04): `core/door` (KDOOR's kinds: swing, slide, lift, tilt, fold, iris, hatch,
  pairs, double-acting, sprung; KDOORLEAF's styles; KDOORHOST's E and tip) in every building kit. What is left is under
  "Doors and glass: what is left" above.
- **One walk mode and one set of controls in every viewer.** Implement walk (first person on the `core/walk`
  floors, steps and slopes, collision with its blocks) everywhere, and standardise the UI and the keys across all
  builds and kit sheets: the same buttons, names and shortcuts (inspector, cut-away, night, polygon tool, walk).
  The Zeijani kit's page (`kits/zeijani/src/92-camera.js`) is one reference (retired 2026-10-18: the kit's sheet and Dhelv
  are on core/host, whose `90-host-camera.js` carries those controls; `kits/zeijani/README.md`, "The engine"). **[web]**
  *Under way (2026-11-09, branch `ccr-55bd6ee1-p1si44-walk`).* The one key map and the one walk mode are
  `core/host/92k-host-keys.js` (`khost.KEYS`; `core/host/README.md`, "The one key map" and "The one walk mode"): a build
  names its controls by id (`KHOST.standard({std: {night, cutaway, door, interiors, shadows}})`) and gets the same button,
  words and key; the walker is sub-stepped (it went through thin walls), `window._walk` lets `tools/harness.py walk`
  drive any page, and every `verify.py` checks `one-key-map` and `walk` (a raised floor stood on, a wall that stops the
  walker) on a page that takes it. A build is **adopted** when its page takes `khost.KEYS`, its controls go through `std`
  and its `--assert` passes both checks.
  - [x] core/engine and every kit on it (`kengine.HOST`, `CORE_DIRS` with `core/walk/box`), each `--assert` passing: Scyvoi,
        Ash Nomads, Desert Nomads, Islanders, Lizardmen, Resources, Post-Apoc (moved onto core/host), Eternian (with interiors:
        `?interiors=1` 58 buildings, 172 rooms, 1021 pieces, no errors), Yeti; Tents (build.py only; its own
        `interiors-reachable` fails, as on the page before: the Tents session's verify was being rewritten)
  - [x] build.py `khost.KEYS`, controls through `std`, `--assert` passing: Construction, Zeijani (its C became X; Night, Door,
        Shadows), Necanyons (N), Verge (E), Span, Girder (E), Reed Lake, Shade, Jimjam, Screamers, Iziz (city and Vernacular: E),
        Ys (city: N; kit), Longsong (its interiors re-baked on the merged kit), Locus and Mungo (E; they read one take)
  - [x] adopted, the key map and the walk passing, the build's own checks failing as on the page before this work:
        Guilin (fruit drawn; foliage attach 31.96%), Pinnacle Rock (N; foliage attach 1.87%), Dalab (swlowlands/glossy
        282,687 instances over the 250,000 cap with no `capWhy`, since it reads the biome in place)
  - [ ] Mav's Refuge (E; the key map and the walk pass): `walk-and-reach` could never read `MRWALK` (the page's script is
        scoped; now `window.MRWALK`, 2026-11-10). Its first real run fails: 370 of 2373 floors unreached from the doors of 1480
        units (284 units with no unlocked door), most of them the stores' floors (`mix.3.store.floor.0`, ...): the interiors'
        stores are not entered from their units' doors (src/57a-interiors.js, 83-mr-walk.js)
  - [ ] Yuni: E is the key map's Door, but F is Yuni's own walker (`DOORS.walk`) and the page hands the host no `KWALK`:
        port Yuni's walker onto core/walk (Locus, Mungo, Girder and Mav's Refuge share the Yuni engine; theirs are on the host)
  - [ ] not yet: the biome kits but Guilin and Necanyons (`khost.KEYS` in `build.py`, the take's Night through `std`;
        Geyser and Godthrone have Day / Night buttons of their own, so N wants a std entry with no button: a 92k option);
        crater-drylands binds L to its fire tool (the polygon tool's key: `keysCheck` reports it); Metropolis (its X);
        Dhelv (its C and N; the Zeijani session); Highlands, Xanadu (the interiors session), Noah's Regret (C and T: record the
        clash), Voth's city target, the isle demo; the sheets with their own camera (kits/ancients, kits/port and
        biomes/dambasins's copy, kits/ringsea, the catalog engine's pages) move onto core/host first. Then `KEYS` joins
        `khost.SHELL` at an all-builds rebuild (that rebuild dropped 2026-12-14 with the HTML pages).
  - [x] the merges of claude/dreamy-tesla-wzp8hw and ccr-55bd6ee1-p1si44 (2026-11-10) change `core/host/95-host-probe.js` and
        `core/biome`: every core/host and biome page not rebuilt since is behind its sources until the all-builds rebuild (dropped
        2026-12-14 with the HTML pages: page staleness only)
  - [ ] tents and round bodies drawn from cylinders and cones register nothing in `core/walk` (the nomads' tents, Tents):
        the walker walks through their cloth (`core/engine/README.md`, "Controls and walk")
- **Interiors in every building kit that has them, with a cut-away.** Integrate `kits/interiors` (its sets, the
  furniture placer through `core/furnish`) into every building kit whose buildings have a corresponding interior
  set, each with a cut-away that opens them. **[G data]** for the plans.
  - [x] Done once in `core/engine` (`91i-interiors.js`; `core/engine/README.md`, "Interiors", 2026-11-09): a kit names its sets in
        `build.py` (`kengine.interiors([...])`); X opens the building nearest the view storey by storey (the host's cut-away),
        `?interiors=1` / U plans and furnishes every building with an item through `core/furnish`, rooms and pieces in core/tags,
        floors and walls in `core/walk`. Wired: Eternian (checked: 58 buildings, 172 rooms, 1021 pieces, no errors);
        Post-Apoc takes its units for the cut-away.
  - [ ] the other sets belong to kits on other engines (Highlands, Iziz, Talia, Pylon, Reed Lake, Yuni, Locus, the Eastern
        Abyssal, the Beast Riders; Zeijani and Noah's Regret on their forks): each wires its own, or moves onto core/engine
- **One flame and heat-haze effect.** Look at `biomes/crater-drylands` and `biomes/throne` (the caldera) and make a
  standard flame plus heat-shimmer effect shared by every build (fires, braziers, burners, lamps, lava). **[G shader]**
- **Water: an audit and one best solution.** Audit the water effects across the builds and settle on the
  best-looking one that appears to run downhill under gravity, leaves no gaps, fills where it should (basins,
  channels, pools) and stays out of where it should not (no water through floors, walls or banks). **[G shader]**
  for the surface, **[G data]** for where it fills.

## Card sheets shown whole *(2026-10-23)*

Most library cards are sheets (three by three plants, or an atlas of pieces). A page shows ONE of them when the slot in
its `materials.json` names a `cell` (the pack carries it; `BIO.libSwap` and n semiarid's `libCard` window the texture
to it) or when the page cuts it by hand (`libCell(..., CELL(i, j))`, or the geometry's UVs: Korona's `cellUV`). Miss
both and every instance shows the whole sheet: n semiarid's steppe grass read as "a sheet of 9" and its maple keys flew
as a sheet (the owner, 2026-10-23; fixed: its inline pack writer dropped `cell`). Korona's punji-pit lids show the whole
`card.litter` atlas (`biomes/korona/KNOWN_ISSUES.md`). The library does not mark a card as a sheet, which is why nothing
caught it.

`python3 tools/textures/cell_audit.py [--list] [<build>]` lists, per build, the slots that take a sheet card with no
`cell` (215 in 25 builds today) and how the build writes its pack. Each slot is a candidate, not a bug: open the page's
code and see whether it cuts that slot by hand.

- [ ] **Audit every candidate slot**, build by build, and give each a `cell` or a hand cut, or a note that the whole
  sheet is meant (a crown card may want a cluster of nine sprays: n semiarid's aspen, blossom, broom, lobed and sage
  crowns are such, unjudged). Biggest first: Throne 39, Crops 44 (it picks cells by code: check how), Korona 15,
  Necanyons 15, Longsong 14, crater-drylands 12, ebadlands 10. Take one screenshot of each judged slot.
- [ ] **The inline pack writers that drop `cell`**: crater-drylands, ebadlands, ehighlands, shighlands, oidong (the Throne's passes it since 2026-11-02),
  Zeijani and Girder each keep a `matlib_pack()` copied from ebadlands that leaves `cell` out of the pack, so a slot
  given a `cell` in `materials.json` still shows the whole sheet. Nothing shows wrong today (their celled slots are cut
  by hand, or not swapped in: ebadlands' `litter`), but it is a trap. Pass `cell` (n semiarid's `build.py`, one line),
  or move them onto the shared `tools/textures/matlib_pack.py`, which keeps it. A page's hashes do not move unless a
  celled slot reaches the page.
- [ ] **Mark sheets in the library**: a `sheet: [3, 3]` (or the atlas's grid) in each sheet card's `meta.json` record,
  written by `tools/textures/cards.py`, so `pack.py` can warn when a build packs a sheet with no `cell` and no
  `"whole": true` saying it means it; `cell_audit.py` then reads the mark, not the source note's words.

## Biomes: the port plan's findings *(GODOT-PLAN.md, re-assessed Oct 2026)*

The nine biome kits are next in the audit order (`GODOT-PLAN.md` 3.3, step 2) and are what milestone M4 (a
first tile in Godot) needs. They start ahead: one core (`core/biome/`), one PRNG, a host reached only through
`BIO.init`, a placement pass (`TREES` records) apart from the draw pass in every kit, an exporter
(`BIO.export`), a probe and `--assert` in each, and pages that match `PORT-BASELINE.json`. The plan and the
order are in `biomes/WORLD.md` ("Against the port plan"); the contract is `biomes/GODOT.md`. Suggested order:
the audit, the shader kinds, tags and ids, the host, the reseeding event, then variants with opt-in heroes.

- **DONE 2026-10-03: the port audit for the ten kits** (tooling, no tag; the scoped hand pass, `GODOT-PLAN.md` 3.3; the text below is what was asked, kept for the record). One finding differs from it: `65-dress` is not a `BIO.grid` pass, it samples the host's shells (`BIO.upFaces` and the like) and puts; its note says so. nwbay has since moved onto the shared core (2026-10-03).
  *The tool part is done (2026-10-02): `PORT-INDEX.md` names the `biome` exporter for every kit on the shared core,
  (nwbay too, since 2026-10-03).* Correct the provisional tags in each
  `biomes/<kit>/PORT.md` and write the split lists into its Notes: `45-host-stage` holds `terrainH`, the water
  and the fields, which are data `core/terrain` replaces (note it "split", not plain host); `55-trees` is
  already a placement pass and a draw pass; `60-floor` and `65-dress` place and draw in one pass (`BIO.grid`
  then `BIO.put`); `85-host-tower` is a preview prop (a builder); `82-host-sky` becomes a `core/atmos` sky
  preset.
- **[G shader] One copy of each biome shader hook, in the core.** The iridescent bark `BIO.iridBarkMat` is
  done (2026-10-12): it was written in five kits (eastabyss, rift unguarded with different signatures;
  nhighlands, shighlands, xanadu guarded), so with several kits resident the last definer loaded won (a residency
  bug: eastabyss before xanadu gave xanadu's boles eastabyss's tints). It is now the `irid` kind in
  `core/biome/30-core-foliage.js`, one definition with Rift's signature and eastabyss's tints as the defaults;
  every kit's baked geometry and tints were proven unchanged. *Done 2026-10-25 (branch `claude/biome-rebuild`):* the
  two-tone gloss bark is `BIO.glossBarkMat` (nwlowlands, swlowlands), the impostor is `BIO.farMat({rule:'irid'|'gloss'})`
  (rift, swlowlands), nhighlands' hanging sway is `BIO.hangMat`, and swbay's and nwbay's phase-driven fauna body is
  `BIO.phaseAnimMat` (`35-core-anim.js`, which swbay and nwbay now list). The kits' names stay as one-line forwards. Proven
  by same-view screenshots before and after (the HTML changes, the pictures do not). Godot's set is now the seven
  shaders: leaf card, bark, iridescent bark, gloss bark, far impostor, hanging sway, fauna body (`anim` and `anim-phase`).
- **[G data] Tags and ids on what the kits place.** Only nhighlands (harvest) and swlowlands carry tags in kit
  data, and no species has its Köppen classes. Put class, species, biome, Köppen and harvest in the `BIO.def`
  options, and give every item, bucket and placement record a deterministic id in build order, so
  `BIO.export` carries them and `core/tags` (Phase 2) takes the kits as they are.
- **[G data] One fauna kit** (Travis's call, `biomes/README.md`): every biome's fauna and the settlements'
  creatures in one kit on `core/biome/35-core-anim.js`, tagged by biome (the item above), each animal's motion
  a function of time (`aP0`/`aP1` paths; the life layer section below). swbay's local `animMat` retires with it.
- **[web] The biome hosts as the first `core/host` customer** (Phase 1). The kits' host fragments
  (`host-stage`, `-sky`, `-build`, `-camera`, `-probe` in ten builds, `host-tower` in eight) are each their own
  version (`PORT-INDEX.md`, host-shell copies), but a kit reaches its host only through `BIO.init`, so these
  are the easiest builds to put on one shell. The stage's terrain, water and fields go to `core/terrain`;
  its DOM goes to the host. `BIO.download()` is split out (2026-10-03) into `core/biome/43-core-export-host.js` [web];
  it joins `core/host/` with the rest in Phase 1.
- **[G data] Placement records carry no LOD level.** Each kit picks a tree's level (hero, lite stand-in, far
  impostor: `T.lv`) as it places it, from the tree's distance to the showcase's LOD spine (`BIO.lodD`): the
  preview's camera baked into the data. Godot has no spine and needs every tree at every level. Placement
  writes level-free records; the draw pass picks the level in the preview; the export carries hero, stand-in
  and impostor as levels of one record (`biomes/GODOT.md`, "Not done yet").
- **[G data] One reseeding event for every kit.** `rng` in `core/biome/10-core-head.js` is mulberry32
  (integer: it ports bit for bit). `h3` is a `Math.sin` hash, and `vnoise`, `fbm` and so every field and zone
  rest on it, which a GDScript generator cannot reproduce. Do together, once: `h3` onto `core/rand` (Phase 2),
  placement seeded by cell (`biomes/WORLD.md`), the level-free records above, and each kit's `terrainH`
  closure baked to the `core/terrain` heightmap. Each of these moves every plant; together they cost one
  screenshot set, one `tools/port_baseline.py --write` and one gallery update, not four. Tune preset views
  after it, not before.
- **[G data] Trees as variants by default, hero trees opt-in (Travis, Oct 2026).** Trunks and branches are
  built unique per hero tree and merged into buckets; only leaf cards, floor and dress are instanced. Godot
  grows the flora at run time (`biomes/WORLD.md`), so unique trees everywhere would mean porting the tree
  builders to GDScript, which the plan rules out (a builder crosses over as its meshes). So: K baked variants
  per species and habit (12 to 24, say) exported as meshes, chosen by each record's seed, with per-instance
  scale, turn and tint; only placement is ported, and the golden test compares records, not meshes. The
  preview gains too: instanced variants instead of unique trees cut held triangles (rift holds 25.7M in 1,737
  meshes) and build time.
  - **Hero trees stay, as an opt-in** (`biomes/WORLD.md`, "Hero trees: an opt-in"). The hero builders are
    kept (each variant is one of their seeds). A record marked `hero` by a site or a hero zone is built unique,
    baked per tile as its own mesh and streamed by Godot, never regrown. First users: Mav's Refuge, whose
    architecture is built on its trees' `trunkR` (and Girder's hypertrees, the same builder), and
    hyperjungle's hero disc. A hero budget per tile; a preview switch between every tree a hero and heroes
    only where opted in.
  - Mav's Refuge's and Girder's `60-trees.js` carry a provisional host tag in their `PORT.md`; they are
    builders, and their trees cross over as meshes with the settlement.
- **[G data] `BIO.export` onto the shared vocabulary** (Phases 3 and 4). Material records onto `{family,
  colour, map, roughness, metal, emissive, doubleSided, alphaTest, hook}`, with `hook` naming a library shader
  (the kinds above); a `convention.colour` per table (the biome export is linear, the atmosphere's sRGB); then
  fold it into `core/export/` as the `krator-world` template. The canvas painters (3 to 9 per kit) bake to
  PNG, which the export already does. *Done 2026-10-13 (`core/export/README.md`, M4):* in the `krator-world`
  container each biome material carries the KMAT vocabulary (family, roughness, metal, specular, hook, lib, scale,
  tint) beside its own kind and options, and library maps travel by reference; `BIO.export` itself is unchanged.
  Open: `hook` still names the kit's kind, not a library shader (stage 2e).
- **[G native] Preview LOD: adopt `core/lod`, stop growing the kits' own.** The plan freezes runtime LOD as
  preview-only. A kit's per-chunk `BIO.range`/`minRange` is data (it becomes Godot's `visibility_range`) and
  stays; `BIO.lodTick` is preview machinery. `core/lod` already knows the biome sets (class `biome`,
  `minPx:0`) and no kit lists it: measure it on rift (clustered proxies for merged buckets, frustum-culled
  instance copies) before any more bespoke culling. The paused rift pass keeps its range data and profiling.

## Underground and interiors *(Menagerie: Moria)*

- **DONE as a registry: `core/walk/20-core-walk.js` (`KWALK`); no build writes to it yet.** **[G data] The carver registers walkable floors and blockers as it builds** (`src/moria/carve.js`).
  `room()` and `passage()` write `{rect,y}` or `{a,b,w}` floors and `[x0,x1,z0,z1,y0,y1]` blocks as they
  build. The walker, the minimap and click-to-go all read that one list, so they can never disagree with the
  geometry. Krator's walk solids (girder `83-walk.js`) and its geometry are kept separately. In Godot the
  same list becomes collision shapes and a navigation mesh source; export it next to the geometry.
- **[G data] Walls are built split round their openings**, not cut afterwards: each wall is pieces left of,
  below, above and right of each opening (`carve.js:28-36`). No CSG is needed, and no hidden faces. The
  geometry exports as it is.
- **[G native] Draw underground only when you are under ground** (`src/moria/deep.js:15-24`). Everything built
  after a marker goes into one group. That group is drawn only when the camera is below the terrain or near
  a gate, and the terrain is hidden while you are under. It saved a laptop from crashing. Screamers' vaults
  and the dam tunnels could use this. Godot: occluders and visibility ranges do this, but the group toggle is
  one line if wanted.
- **[G data] Fade to dark underground, and carry a lantern** (`deep.js:26-41`): ease a 0-to-1 "under" value.
  Scale the sun, hemisphere and ambient down from the values the day/night code just set, close the fog in to
  black, and move a camera lantern that already exists at intensity 0. Lights are never added or removed,
  because that recompiles every material. Export the "under" volumes and the curve; Godot drives its
  Environment the same way.
- **[G native] Three moving lights for a whole city** (`src/moria/realm.js:31-44`). There are a few point
  lights, moved four times a second to the nearest of a list of light spots. Hundreds of lamp heads are one
  InstancedMesh of unlit material. Godot's Forward+ renderer handles many lights; the pool still matters on the
  Mobile and Compatibility renderers. Export the light spots either way.
- **[G shader] Shafts of daylight without lights** (`src/moria/halls.js:163-172`): an additive open cone from
  the window to the floor, an additive pool on the floor, and a bright sky card behind the opening.
- **[G shader] "See inside": the mountain as glass** (`deep.js:46`): terrain at opacity 0.18 with depth write
  off. Hidden features (the Endless Stair) are drawn only in that mode.
- **[G native] Polished stone underground uses Phong** (per pixel) so lantern light runs in the walls. Lambert
  is per vertex and loses a small light on big planes. Godot shading is always per pixel.
- **[G data] One switch for lit and dark states** (`src/moria/city.js:259-262`): a whole city changes from
  inhabited to ruined by swapping colours and emissive intensity, never geometry. This fits Krator's ruins and
  inhabited variants. Export both palettes.
- **[G data] The generator checks that every hall is covered by rock** (`tools/make-moria.py:20`). This could
  be an assert in `verify.py` for carved builds; run on the export, it guards the Godot side too.

## Interiors *(Menagerie: the Backrooms, `src/backrooms/`)*

Krator's interiors planner (`kits/interiors/src/46-planner.js`) already splits a floor plate, cuts openings
and outputs walls, doors and a room graph, so the layout side is covered. What the Backrooms adds is about
making many rooms look lived-in cheaply.

- **[G data] Light baked into vertex colours** (`level.js:216-241`). Every surface is cut into a grid of about
  0.6 m. Each vertex adds up the ceiling panels within 7 m that it can see. Visibility is a 2D walk along the
  grid lines, so light goes through doorways and walls cast shadow. A direct term and a soft fill term are
  clamped to 1.7. The cost is nothing per frame and no real lights. Godot's LightmapGI cannot bake rooms
  generated at runtime, so export the colours as mesh `COLOR`. Use it for furnished rooms, with the catalog's
  lamps as sources.
- **[G shader] Per-lamp flicker without lights** (`level.js:176-188`, `:437`). Each vertex stores how much of
  its light comes from a flickering panel and that panel's phase (attribute `aF`). The shader dims by
  `share·(1−flick(t,phase))`, so the wall flickers with the lamp. Lamp state is on, dead or flickering.
- **[G data] Grime from world-space noise, not in the texture** (`textures.js:7-9`, `level.js:243-252`).
  Textures are one clean repeat at real size (wallpaper 1.2 × 3 m, a ceiling tile 1.2 × 0.6 m). Stains, damp
  creeping up walls and puddles go in vertex colours from fbm over world position, so no stain repeats.
  Stains tint brown rather than grey. This fits every Krator interior and ruin.
- **[G data] Room-variety rules as numbers, one generator per level** (`level.js:28-51`):
  - the chance two rooms merge, leaving columns where the wall would be;
  - partial walls that stop short;
  - one-door versus full-width openings;
  - weighted ceiling heights, with narrow halls more often low;
  - a lighting mode per room: full, alternate, dim or dark, with rates for dead and flickering panels;
  - lamp colour, ambient light and fog.
  Office, car park and pool hall are one generator with three presets. Worth adding to the interiors
  programmes as a `variety` block.
- **[G data] Streaming interior chunks from the seed** (already listed under Worlds): each chunk boundary
  forces one opening, so neighbours always connect.
- **[G shader] Pool caustics** (`level.js:199-213`): two crossed sine fields, `pow(|a+b|·0.6, 3)` for the
  bright lines. Ten lines; useful for baths, cisterns and fountains.
- **[G data] Procedural ambient sound** (`sound.js`): mains hum as a 120 Hz sawtooth through a band-pass, a
  60 Hz square, a high whine and hiss, all slowly modulated. Each level swaps the recipe. The parameters
  port to Godot's `AudioStreamGenerator`; the Web Audio code is [web].

## Props to harvest into the catalog *(Menagerie)*

Most Menagerie props are city-scale, one primitive each, so few are worth taking. The ones listed are pure
geometry merged per material, so they are **[G data]** unless marked otherwise. Convert each to the
`kits/furniture/SPEC.md` shape (`F.*` and palette keys, a declared size). Iziz's and Voth's props are
Krator's own already.

**Real gaps:**
- **Siege engines** (`src/middleearth/hosts.js`):
  - a counterweight trebuchet (`mkEngine`, :249) whose beam sits on a pivot group, so it can swing; it needs
    a sling and a windlass added;
  - a four-storey siege tower (:293) with braces, a hide front, wheels and a drawbridge;
  - a ram slung on chains under a wheeled gantry (:327, parametric length and radius).
  Suits Beast Riders, Voth and Republican. They are too big for furniture, so make a small siege kit or a
  `type:'engine'`. The pivot maps to a Godot AnimationPlayer.
- **Pressurised outpost modules** (`src/europa/details.js:54`, one recipe with a `kind`):
  - a hull on legs with domed ends, an airlock door, a window strip and an antenna; the lab version adds a
    radiator;
  - a domed tank;
  - a ribbed Quonset garage;
  - a steam-pipe run on trestles (:27).
  For Ancients sites, intact or ruined, and post-apoc. Low effort. (Its dishes duplicate
  `kits/ancients/src/86-dish.js`.)
- **Vehicles** (`src/arrakeen/machines.js`):
  - an ornithopter with hinged wings (:20);
  - a carryall whose grapples drop and whose suspensor bags fill (:46);
  - a tracked harvester (:73).
  Each is a factory returning a Group with `update()`. The silhouettes are recognisably Dune, so reshape them
  before taking them. For Ancients, post-apoc and the Iziz spaceport.
- **A shoji and tatami building kit** (`src/infinitycastle/kit.js`):
  - `room()` in ken modules (:74): tatami, fusuma, shoji, a veranda, a hipped roof and a paper lamp;
  - galleries, stairs and bridges;
  - sliding panels.
  It is already data-shaped (`B.box/quad/beam` by material name). The paper surfaces are canvas textures
  [web]; bake them to PNGs. For Republican's Korean strand or Xanadu.
- **Signage** [web for the text] (`src/fleshpit/signs.js:20,51`, `src/nightcity/neon.js:39,107`,
  `src/kowloon/life.js:132`): boards, backlit signs, blade signs, projecting signs on arms. Kowloon's window
  cages, AC units and pipe bundles (:105) suit post-apoc facades. Bake a PNG atlas of Krator strings in izani
  glyphs. Do not port neon.js's `BRAND` table, which holds real trademark names.

**Ideas for existing pieces:**
- **Guardian statue** (`src/moria/city.js:71`): a robed, bearded figure with an axe, scaled by height. A
  generic ruin statue.
- **Forges** (`src/moria/city.js:148`): take the hood and chimney, and the glowing pour channel. In Godot the
  coal and the pour need emissive materials.
- **Festival marquee** (`src/shire/party.js:26,35`): three peaks, a valance and trestle tables, plus
  pavilions. For Rustic.
- **A lofting toolkit for hull builders** (`src/starship/parts.js`: `lathe`, `tube` with cross-sections,
  `sweep`, `grille`): could help `kits/ringsea/src/42-rs-hull.js` and the Ancients.

Skip: the street furniture (one primitive each), Moria's headframe, carts, chests and well, the gondolas, and
the pumpjack. Krator's are better or the same.

## Shafts, caverns and organic interiors *(Menagerie: the Flesh Pit, `src/fleshpit/`)*

Krator has no vertical shaft, cavern network or organic interior. The eastern abyss paints its shelf wall on
a backdrop sphere, and `core/terrain/36-core-carve.js` only does overhangs. Candidates for a new
`core/terrain/37-core-shaft.js` beside carve, and for locus, eastabyss and the screamers' underground:

- **[G data] The shaft as a profile, with layers in data** (`organism.js:50-75`). `radiusAt(d)` interpolates
  radius per layer, adds cavity bulges and pinches at layer boundaries; `wallAt(d)` flares the mouth to meet
  the hole cut in the ground. Every other module places itself from these two functions. The profile could
  feed carve's `recessD`, so the heightfield opens over the shaft.
- **[G data] The shaft wall** (`organism.js:164-206`): rings of 72 vertices every 6 m. The radius is
  multiplied by wobble, wandering veins (`pow(max(cos),7)`), grooves and creases. Vertex colour darkens with
  depth. Pure array maths, so it becomes an `ArrayMesh`. Rock or a sinkhole with a different palette.
- **[G shader] A strata cut-face shader** (`section.js:91-176`). Depth below the local ground is warped by
  fbm into bands: soil, laminated rock with cracks, seams, then folded beds. Each bed has its own thickness,
  creases between folds, `fwidth`-faded fibre, a wet sheen along each fold crest, lens bodies the beds bow
  round, and beds sagging round the shaft. Every input is world position. With a rock palette it is a
  geology material for any cliff or cut face (`core/materials`). Krator's strata today are `sin` shelves
  (`settlements/highlands/src/73-hl-carve.js:217`).
- **[G native] Back faces only for interiors** (`organism.js:110-115`): walls drawn `BackSide` with faces wound
  outward. From inside you see the far wall; from outside the near wall vanishes, which is a free cutaway.
  Godot: `cull_front`.
- **[G shader] Fluid that fills a volume to a level** (`lungs.js:41-48`): a copy of the cavity mesh whose
  vertex shader clamps `y=min(y,uLevel)`. It is a flat-topped body that rises as `uLevel` animates. For
  flooding cisterns, basins and ruins.
- **[G data] Side tunnels from a small spec** (`tunnels.js:41-110`): `{d,a,r,len,bends,wander,drift,state}`
  makes a Catmull-Rom tube that drifts in plan and depth. A black cap at the far end makes the light die
  rather than the tunnel stop. The mouth gets a bulkhead, a grille, a ladder and a blinker. `state`
  (sealed, surveyed, worked) adds rails, a cart and work lamps. Godot: `Path3D`.
- **[G shader] + [G data] Breathing** (`organism.js:78-107`): a sine wave running down the axis pushes
  vertices radially in the vertex shader. The same function in JS drives the matching machinery (rams), so
  steel and wall stay in step. It is the injection technique `core/biome/30-core-foliage.js` already uses
  for sway.
- **[G shader] A pulse band running along a conduit** (`anatomy.js:30-46`): emissive
  `pow(max(0,sin(phase+y·k)),sharp)`, with a two-stroke heartbeat. For glowing conduits, ley lines and power
  cables (`core/materials`). See also City 17's climbing pulses below.
- **[G data] Lamps hung by who installed them** (`organism.js:131-141,893-906`): the colour names the owner
  (sodium, fluorescent, mercury vapour). Strings every 40 m, denser where people walk. All glows are one
  additive point cloud. Wall brightness scales with depth. An `underground` atmos preset.
- **[G data] Organic forms:**
  - brain-fold bulbs from crossed sine fields, with groove depth reused as colour (`springs.js:44-73`);
  - lobed lungs (`lungs.js:54-96`);
  - a branching tree steered to stay inside a volume (`lungs.js:104-152`), for roots, coral and cave growths
    (`core/biome` trees have no containment test);
  - wall growth whose density rises with depth, merged per material (`organism.js:226-279`).
- **[G data] Visitors:** queues that advance a slot every 5 s, and evacuation blended to the nearest exit with a
  per-person delay (`visitors.js:35-52,129-160`). Krator's crowds have neither. Creatures that climb the
  wall by riding `wallAt(d)` (`fauna.js:178`).

**City 17's climbing light pulses** (`src/city17/landmarks.js:104-115,163-167`) are not a shader. Each conduit
is a column of nine translucent unlit boxes, and the pulse is a separate bright box. Every frame its height
is `fract(time·speed + phase)` mapped onto 10–90% of the tower. It is pushed out from the axis by the tower's
own width at that height (`wid`, `dep`), so it hugs the taper. Its opacity breathes with a sine and with
night. **[G data]** as written: a pure function of time, which Godot can drive identically. The cheaper way
in both engines is the pulse-band shader above, **[G shader]**: one emissive band on the conduit material,
with no extra mesh.

## Small set pieces worth taking *(Menagerie)*

- **[web] → bake to PNG, or [G shader] A painted pine on gold leaf** (`src/infinitycastle/mats.js:92-122`,
  `fusuma()`). These are the sliding panels at the back of every room, including Muzan's lab. It is painted
  on a canvas:
  - gold leaf laid in 14 px squares, each a little different, with fine seams;
  - bands of cream cloud (suyari-gasumi) in rounded strips;
  - rows of wave arcs along the foot;
  - a pine drawn as a recursive branch: quadratic-curve limbs that narrow by 0.6 a step, with an ellipse of
    needles at each joint;
  - black lacquer frames and round pulls.
  It is painted across four panels so a run reads as one picture. The recursive pine is a small, reusable
  recipe for any painted screen, mural or banner (Xanadu, Republican). Bake it to a PNG for Godot, or keep
  the recipe as data and paint it at export.
- **[G data] + [G shader] A glowing floor sigil** (`src/infinitycastle/places.js:291-294,409-424`, Akaza's
  hall). A 1024² canvas is drawn with `shadowBlur` for the glow: rings, twelve needles with branch ticks that
  make it a snowflake as well, diamond points and a tick rim. It lies on a plane 3 cm over the floor with
  **additive blending and depth write off**, tinted cyan. Each frame its opacity breathes
  (`0.7+0.25·sin(1.3t)`) and it turns slowly (`0.05t`). A cyan point light and a glow sprite above make it
  light the room. Repurpose it for ritual circles, Ancients floor seals, portals and landing pads. In Godot:
  a `Decal` with emission, or an unshaded additive quad; the sigil could be drawn in a shader from polar
  coordinates.
- **[G shader] Horizon fire-glow behind the far range** (`src/minastirith/shadow.js:58-67,124`). It is one
  plane at 0.99 of the backdrop radius, a little north of east, facing the camera. It uses an additive
  shader (`One, One`) with no depth test, drawn just after the sky (`renderOrder -0.7`). The fragment is an
  elliptical Gaussian, `exp(-r²·9)` with y stretched 2.2×, in deep orange. Its strength breathes with two
  slow incommensurate sines (`0.55+0.15·sin(0.7t)+0.08·sin(3.1t)`). The same file lights the underside of
  the cloud deck red toward the fire (`:96`: `exp(-max(d.y,0)·7)·smoothstep(-0.2,0.8,d.x)`).
  - **For Krator's far volcano:** swbay's far-country volcano (`biomes/swbay/src/45-host-stage.js:212-252`)
    and Voth's baked volcano dome (`settlements/voth/src/21-sky.js:188+`). Put the glow on the volcano's
    bearing, raise it at night through `atm_night`, and tint the low sky and the base of the plume.
  - In Godot it is a quad in the sky layer, or the same Gaussian added in the sky shader on the volcano's
    direction, which is simpler.

## Fixes *(Menagerie runtime)*

- **[web]** Recover from a lost WebGL context: `preventDefault` on `webglcontextlost`, show a panel, restore.
  No Krator build does this (`src/core/shell.js:31-43`). One place for it is `gallery/krator-bar.js` `tune()`.
- **[web]** Isolate errors per subsystem in the frame loop. In Voth, `updateLife`, `skyAdvance` and the HUD
  sit outside the try (`settlements/voth/src/80-camera.js:303-319`), so one throw means it never draws again.
- **[web]** Isolate errors per pass in the build, too (`src/core/diag.js`, `section(name, fn)`: the error goes on
  screen under the pass's name and the next pass runs). In Krator a throw at the top level of one fragment stops
  every fragment after it, so a broken flora pass leaves a blank world; Locus's `window.onerror`
  (`settlements/locus/src/00-head.html:96`) reports it but does not carry on. The fragments share one scope, so
  wrap each pass's call (terrain, buildings, flora, life, dressing), not each file. Belongs in `core/host/`
  (`GODOT-PLAN.md`, `92-host-panel.js`) beside the loop's isolation above.
- **[web]** Input guards: clear held keys and pointers on blur and on hidden tabs; end a pointer when
  `buttons===0`; ignore keys while typing (`src/core/input.js`).
- **[web]** Leave a cut plane installed and park it at `constant=1e7`, instead of swapping `clippingPlanes`
  and recompiling (`settlements/yuni/src/76-doors.js:259`, `kits/interiors/src-walk/70-walk.js:213`).
- **[web]** Call `renderer.compile(scene,camera)` before hiding the loader.
- **[web]** Redraw the shadow map only when the target moves or the sun turns.
- **[G native]** Adaptive resolution (detail before pixels, remember a ratio that failed, hysteresis). Godot
  has resolution scaling built in; the controller logic would carry over if it is ever needed there.

## Rendering ideas *(Menagerie)*

- **[G shader]** Cloud shadows and rain darkening through one shared shader chunk (`src/core/env.js:102-118`).
  Godot: a shared `.gdshaderinc` over the `atm_*` globals; apply the cloud shade in `light()`.
- **[G shader]** Lit windows as an emissive texture for massed and distant facades
  (`src/engine/stages/03-blocks.js`).
- **[G shader]** Lamp schedules computed per instance on the GPU (`env.js:82,192-197`). This matches
  `core/atmos/GODOT.md`, which already puts hours in `INSTANCE_CUSTOM`.
- **[G native]** A dithered fade before LOD drops an object (`env.js:170-181`). Godot's visibility range has a
  dithered fade mode.
- **[G shader]** Fill a cut solid by drawing its back faces as flat hatching (`src/blame/mats.js:166-176`).
  Godot: `FRONT_FACING` in a `.gdshader`.
- **[G native]** A per-frame bounding sphere for movers, so off-screen herds and boats are culled. Godot: a
  MultiMesh `custom_aabb`.
- **[web]** One shared polygon-offset ladder. **[G data]** A shared mitred ribbon helper for roads, rivers and
  walls, whose output is plain geometry.

## Surfaces *(spiderbench, github.com/xikhar/spiderbench, read 2026-10-05; detail in `core/materials/PLAN.md`, "From spiderbench")*

- **[G shader]** Analytic coursing: ashlar and brick joints from UV math and a per-block hash, not a painted
  canvas. A `coursing` TEX kind, pilot on Voth's canton walls.
- **[G shader]** `breakup` gains `rough` and `grime`; grime samples one shared streak sheet (8 by 16 masks, each
  opening picks a cell by hash). One generated image; prompt to write in PLAN.md.
- **[G native]** A detail normal at close range: record field `detail`, Godot `detail_normal`; one shared
  `detail.*` library set.
- **[G data]** Any hash shared between placement code and a shader is written once in `core/` with GDScript and
  `.gdshader` twins and a comparison test.

## Worlds *(Menagerie)*

These are the best Godot candidates: generators whose output is data.

- **[G data]** One land-cover map per world, read by both the ground shader and plant placement
  (`tools/make-yellowstone.py:457-575`, `src/yellowstone/nature.js`). In Godot it is a splat texture for the
  terrain shader and the input to placement.
- **DONE: `KRELIEF.fields` in `core/terrain/38-core-relief.js`; no build uses it yet.** **[G data]** A warped-lattice field and hedgerow generator for the highlands and lowlands
  (`tools/make-shire.py:152-178`).
- **DONE: `KRELIEF.range`, `join` and `volcano`.** **[G data]** Mountain height functions: range walls, junctions that don't double up, volcano cones
  (`tools/make-mordor.py:84-181`).
- **[G shader]** Distant mountain ranges drawn at their true angular size as a backdrop
  (`src/minastirith/shadow.js`). A seamless open world may not want it, except for ranges beyond the map.
- **Data side DONE: `KRELIEF.river` (surface and slope per vertex); the foam shader is still to do.** **[G data] + [G shader]** River foam driven by slope (stored per vertex), and a water surface that never
  climbs downstream (`src/rivendell/water.js`, `src/isengard/isen.js`).
- **DONE in Girder (`settlements/girder/src/83-walk.js`):** the walker is a circle that slides round corners and along walls at any angle (closest-point push-out), and it rides the lift cages (the cage floor is a solid that moves with the cage, and a walker aboard sends the lift off). Girder's stair flights, which sloped the wrong way, are rebuilt with treads.
- **[G native]** Pull a buried camera back along its line of sight (`src/blame/main.js:115-142`): Godot has
  SpringArm3D. A circle walker with corner push-out (`src/backrooms/level.js:395-419`), and a lift you can
  ride: CharacterBody3D does both, platform motion included.
- **[G data]** Chunks generated from the seed alone, with doors forced at chunk edges
  (`src/backrooms/level.js`). This is the same tile-by-tile loading `biomes/WORLD.md` plans.
- **[G data]** Timed set pieces as pure functions of t, publishing signals on a bus (`src/fleshpit/incident.js`).
- **[G data] + [G shader]** Tides: one sea level that everything at the shore reads (`src/beachcity/details.js`,
  `ctx.sea`). Beach City's holds the tide (high water, half a metre lower twice a day by the clock, or held low or
  high by a button, easing rather than jumping), a swell of a few centimetres and the events' drain and surge; the
  water sheet, the surf lines, the boats and the swimmers all follow it, and ground below the waterline is
  coloured wet sand and sea bed. For Krator: `seaLevel(t)` as a pure function in `core/atmos` beside the wave
  field, driven by `core/clock`, with the build's shore lines, moorings and wet-ground mask reading it rather
  than a constant. Port, Ys and the Ring Sea are the first takers. In Godot it is one global shader parameter
  plus the same function in GDScript for anything that floats.

## Water *(audit of every wet surface and Halcyon, github.com/billpwchan/halcyon, read 2026-10-10; the plan is `core/atmos/WATER.md`)*

**Refactor-scale: it touches `core/atmos`, `core/terrain`, sixteen biome hosts and about thirty-five pages, so it goes
with `full-refactor`, not on `main` while the refactor is paused.** Thirty-nine builds draw water; five take the shared
wave field, the rest run ten different ripples or static materials, nine clocks never wrap, nothing but the Ring Sea's
hulls floats, and no water reflects the sky. `WATER.md` section 1 is the table.

- **Phases 0 and 1 started (2026-10-12): `core/water/` exists** (README, data and twins for the six kinds, the node test,
  open water on the CDLOD mesh with skylight and Jacobian foam); the Ring Sea kit and the geyser basin take it. Next: the
  rest of Phase 1's takers (WATER.md section 5), then the shore field.
- **[G data] + [G shader]** `core/water/`: one module with six kinds (open, shore, flow, fall, still, wet), each with
  a data side and a CPU twin (`heightAt`, `flowAt`, `seaLevel`), one clock (`atmWaveT`, whole cycles), skylight
  reflection and depth absorption. A build names its kinds and writes no water shader.
- **DONE for ringsea and geyser (2026-10-12), `core/water/50-core-water-draw.js`.** **[G native]** A CDLOD water mesh (Halcyon: instanced 17×17 nodes, 13 levels from 8 m): ends ringsea's swell
  fading past 600 m and Voth's 75 m rim cells. First, and independent of the wave model.
- **[G data]** A distance-to-shore field (jump-flood on the land mask) driving shoaling, a breaking lip, swash and wet
  sand. The one visible upgrade for every coast.
- **[G data] + [G shader]** One flow shader for every river ribbon: a flow field from `KRELIEF.river` (its slope is
  stored and unread), advected normals, foam from slope, convergence and bank distance. Falls arc; plunge pools churn.
- **DONE (2026-10-12, core/water open water).** **[G shader]** Foam as the Jacobian with a 1.8 s decay (the Ring Sea kit has the first half).
- **[web] now, [G shader] later** The FFT ocean as an opt-in second backend behind `atmos_waves` (three 256²
  cascades, deterministic seed, 76-mode CPU twin), for the worlds whose sea is the subject. After the above.
- **[web]** A 512² ripple sim for wakes, plunge pools and fountains.
- `W.wet` is computed by the weather and read by nothing: wet ground is the cheapest row.

## Lava *(Menagerie: the fire on Kharak, `src/homeworld/kharak.js:15-61`)*

Krator has no molten lava. swbay's flows are cold vertex colours (`biomes/swbay/src/45-host-stage.js:231-236`),
and its plume is a chain of spheres.

- **[G shader] A lava field shader.** *Done in part 2026-10-25 (branch `claude/biome-rebuild`): `core/atmos/fx/89-atmos-fx-lava.js`
  (`ATMOS.lavaMaterial`, `PRESETS.lava`), lifted from the Throne caldera's lake, an integer hash, the module clock, a `flow` drift
  and a `channel` mode; the caldera's lake and the tube's stream take it. Still open: the downslope flow map (one drift per
  surface today) and the emission output for bloom (it returns `hotK`; the three.js page writes colour only).* Kharak's fire is a single fragment shader, with no particles. Fire fronts
  are a thin band where a drifting fbm crosses 0.5. A finer front drifts the other way. Embers come from a
  high-frequency fbm, only on the burnt side. A `burn` 0..1 uniform blends the whole effect in. To make it lava:
  - sample world xz in metres, using a tiled 3D noise texture rather than `fract(sin())`, which loses
    precision at world scale;
  - drive the drift with a downslope flow map, blended in two phases, instead of one constant drift;
  - put fronts and embers in emission so they glow at night and bloom (Godot: WorldEnvironment glow);
  - put voronoi plates under the front band, so the cooling crust reads as plates and cracks;
  - drive it from `atm_time`, and ease `burn` per second, not per frame.
  A Godot sketch is about ten lines (`EMISSION` from the front band and the embers). It suits lava lakes and
  fields; channel flows need the flow map.
- **[G data]** The numbers become an atmos preset: `{kind:'lavafield', scale, flow, frontW, colours, burn}`.
- **[G native]** Sparks and steam: GPUParticles3D, with parameters taken from `src/core/dust.js:13-52` (drag,
  gravity, wind, life, alpha curve). The steam is atmos's existing `smoke` steam preset.

## Geothermal terrain *(Menagerie: Yellowstone, `src/yellowstone/landmarks.js`, `nature.js`)*

Krator has no geysers or hot springs. Combined with the lava field above and the land-cover sinter class
(Worlds), these would make a geothermal biome.

- **[G data] → [G shader] Hot-spring pools** (`landmarks.js:56-83,172-189`). The pool is painted rather than
  modelled, because what it is is colour.
  - The colour is a radial palette ramp from centre to rim. The blue centre is water too hot for life; each
    ring outward is the bacteria that can stand that temperature. There are five palettes (prismatic, blue,
    glory, emerald, opal).
  - Round the pool: a pale sinter apron fading at its edge, a lobed bacterial-mat band, runoff rays streaked
    outward, and a scalloped sinter lip.
  - It is laid as a flat disc at the highest ground under it (`topOf`), with polygon offset. A glossy
    low-opacity Phong skin on top reflects the sky, which is most of what a pool looks like.
  - Options: an optional crater wall, and steam vents scattered in proportion to the area.
  - About two thousand small springs are instanced coloured discs with a rim (`nature.js:254-267`).
  Today it is a canvas texture [web]. As data it is the palette stops, the pool fraction, the ray count and
  a seed, which make a short Godot shader: a ramp on radius, with the lobes and rays from angular noise.
  It also makes an atmos `hotspring` fx kind.
- **[G shader] Geyser eruptions, entirely on the GPU** (`landmarks.js:94-121`). Each drop is a point with a
  seed. Its height is a parabola solved in the vertex shader from `uTime`, for a column height `H`, so no
  per-frame work is needed. One `uAmp` strength sets how many drops are airborne and how high they go, so
  the same points serve pre-play splashing, the full column and the dying away. A `fountain` flag throws
  bursts at every height. A second point cloud makes the steam cloud that drifts downwind
  (`cloudPoints`, :122+); it is heavier on cold mornings and at night (:169).
- **DONE: `KSCHED.eruption` in `core/sched/20-core-sched.js`.** **[G data] The eruption schedule** (`landmarks.js:162-167`): `interval`, `duration` and `phase`, as a pure
  function of time. The strength ramps up over 3 s and holds; there are 50 s of splashing beforehand and
  40 s of fading cloud afterwards. Godot evaluates it identically.
- **[G data] Rimstone terraces** (`landmarks.js:186-215`): lobed extruded steps laid along the steepest
  downhill direction, in flights of three. Active steps are white and orange with blue pools and steam; dry
  ones are grey.
- **[G data]** A sinter cone (a lathe, :217) and mud pots (a stippled disc plus bubbling domes, :223).

## Effects: new core/atmos fx kinds *(Menagerie sci-fi scenes)*

Every Menagerie particle effect is stepped on the processor. Take the parameters, not the code: Godot's
GPUParticles3D, FogVolume and Decal read them directly.

- **[G data] → [G native] `jet`:** ballistic grains under gravity alone (`src/europa/grains.js:18-45`,
  `src/europa/ice.js:163-185`). It starts full, because each grain is placed at a random point along its arc
  (Godot: `preprocess`). Presets `plume` and `vent`, with g as a parameter.
- **[G data] → [G native] `dustburst` plus a `dust` weather mode:** velocity relaxes toward the wind with drag
  (`src/core/dust.js:13`). The Coriolis storm front (`src/arrakeen/events.js:81-96`) crosses at 110 m/s; as it
  passes, fog goes to ×90 and dust brown, the sun to ×0.15, with static flashes. Godot: a moving FogVolume
  plus Environment fog. `ATMOS.W` has no dust mode today.
- **[G data] → [G native] `burst`:** explosion and impact: a flash, a flat ring, sparks and a scar left on the
  ground (`src/homeworld/fleet.js:96-110`, `src/europa/events.js:107-121`). Godot: one-shot particles and a
  Decal. Krator has no explosions.
- **[G data] `exhaust`:** an engine glow disc plus a plume cone, with drive-state presets taken from Voyager's
  warp sequence (`src/voyager/ship.js:246-283`: idle, hot, flare). Trails: GPUParticles3D trails.
- **[G shader] `portal`:** counter-rotating spiral discs, opening as `sin^0.6` (`src/babylon5/station.js:735-760`).
- **[G native] `airbox`:** a haze box (`src/blame/city.js:113-124`); in Godot, a box FogVolume.
- **[G data] `sign`:** text, colour, size and pulse (`src/nightcity/neon.js`); in Godot, a `Label3D` with
  emission, its halo in `glow`.
- **[G data] An `events` export block:** a random-event scheduler with `every:[min,max]` and an `active()`
  gate (`src/core/happenings.js:19,73`).
- Sky module, not atmos, **[G shader]**:
  - drifting cloud bands on the gas giant, from the latitude-stretched, drifting fbm cloud shell
    (`src/homeworld/kharak.js:68-83`); the giant's rim already exists. No night-side city lights: it is a gas
    giant;
  - a galactic band in the star field (`kharak.js:92+`);
  - a rotating-habitat sky: an axial sun tube that dims rather than sets, with land overhead
    (`src/hab/world.js:40-63,357-368,539-560,622-650`).

## Life layer: motion as a function of time *(Menagerie ship behaviour)*

Voth's life layer is integrated state. Ships cycle docked, away, arriving and departing, with avoidance nudges
and departures picked at runtime (`settlements/voth/src/78c-life-ships.js`), so Godot cannot reproduce it from
the clock. The interiors walkers (`kits/interiors/API.md` §8) and the Ring Sea vessels (`rsWayPose`) are
already pure functions of t, and are the model.

- **Evaluator DONE: `KSCHED.timeline` and `KSCHED.slots`; moving Voth's ships onto it is still to do.** **[G data] Schedules as data:** `{route, period, phase, segments:[[dur, ease, from, to]...]}`, as for
  Homeworld's lifters and collector (`src/homeworld/fleet.js:135`: 14 s up, 6 s docked, 13 s down, offset per
  craft). Bake Voth's nav routes at build time, resolve slot conflicts offline, and drop the runtime
  avoidance and the random departures.
- **DONE: `KSCHED.formation`.** **[G data] Formations:** offsets in the leader's tangent frame (`fleet.js:130`, Babylon 5's diamond). Use
  them for coast-guard escorts and strider convoys.
- **DONE: `KSCHED.approach`.** **[G data] A queued harbour approach:** closing distance `9000(1-u)^1.6`, so ships slow as they arrive;
  lateral offsets merge into the lane, then a final alignment (`src/babylon5/station.js:624-700`).
- **[G data]** A closed-form launch from a rotating frame (Babylon 5), for habitats. Arrivals keyed to the
  schedule, spawning and despawning on it.
- **[G shader] Pose on the GPU:** once pose is a function of t, put phase and parameters in
  `INSTANCE_CUSTOM` and pose each instance in the vertex shader. No per-frame uploads, in three.js or Godot.
- **[G native]** Engine lights that stay a fixed size on screen: a MultiMesh of billboards with `fixed_size`.
- Avoid integrated pursuit (Homeworld's defenders) unless it is seeded and stepped at a fixed rate.

## Testing *(Menagerie)*

- **[web] A route walked by scripted input.** From OhMyGame's QA skill (WhiteTowerAI, GitHub, read 2026-10-10;
  the rest of it is an agent harness with nothing for Krator): "build success establishes compilation, not a
  playtest". Krator's verify covers build, logic and the screenshot; the missing kind is interaction. A verify step
  that sends the walker along a route by scripted keys and asserts the end position and an empty console, on the
  shared harness when `full-refactor` merges.
- **[G data]** Layout fingerprints compared with saved goldens, which can prove a refactor changed nothing in
  the world. Refuse an empty fingerprint. Taken over the export, the same fingerprint can check that the Godot
  import placed what three.js built.
- **[web]** Fail on WebGL and shader errors in the console.
- **[web]** Voth: set `_ready`, and replace the fixed sleeps with "N frames since ready".
- **[web]** `tools/test-all.py -j N`, running the `core/**/test-*.js` unit tests first; `build.py --check`
  for a stale `dist/`.
- **[web]** One shared `tools/harness.py` instead of 25 copies inside the `verify.py` files.
