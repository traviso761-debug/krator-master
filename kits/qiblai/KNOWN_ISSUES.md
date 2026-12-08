# kits/qiblai: known issues

- [ ] **The culture `qiblai` is not in core/tags' vocabulary yet.** The kit tags its buildings `culture:'qiblai'` (the owner's brief);
  `core/tags/52-core-tags-vocab.js` does not list it, so `KTAGS.page.audit()` counts it as an unknown value (counted, never thrown).
  Adding it moves every page that takes core/tags, so it waits in `TODO.md`, "Ride along with the next all-builds rebuild".
- [ ] **The eight monasteries have no names beyond their colours** (PLAN.md section 9, item 1). Each has its own colour (the
  owner, 2026-11-11: crimson, saffron, gold, green, turquoise, blue, violet, white; `QSPOKE`, `src/89q0-qb-helpers.js`) and is called
  by it ("Great monastery (spoke 4, Green)"). The council is named: the Prismarchy, its abbots the Prismarchs, whose thrones and
  banners in the Hall of the Decree wear their colours; the Rainbow Temple's eight banners face their monasteries (spoke i on the
  bearing i x 45 degrees from north: the city's plan, Q7, must put each monastery on its spoke's bearing).
- [ ] **The mixed rich street leaves a 4 m alley after the Xanadu merchant's konak** (`xa_rich_c`): it draws 3.3 m past its plot's `w`
  (its cumba), which the street audit measures. A fix belongs in `kits/xanadu` (an honest `w`), not here.
- [ ] **Two Qiblai textures are owed** (the owner, 2026-11-11: "sure new textures"): the beaten-gold roof sheet and the prayer-wheel
  copper with mantra relief, `core/materials/PROMPTS-NEEDED.md` section 58. The dressed ashlar is in: `stone.sandstone.ashlar` as the
  kit's own family `qAshlar` (`materials.json`, `tex/`, bound by `src/89q0z-qb-matlib.js`) on the plinths, the walls' bases and the ghats.
- [ ] **kits/interiors: a fixture with a small front clearance blocks the wall pieces** (found 2026-11-11, a node probe on the
  interiors core): one room fixture whose `clearance.front` is under 0.4 m (0.2, 0 or absent) anywhere in a room leaves the placer
  unable to fit a required wall piece (the shrine's altar, the hall's table): "no-fit". The kit floors every fixture's front at 0.4 m
  (`qnRoomRec`, `src/89q5-qb-interiors.js`); the fix belongs in `kits/interiors/src/45-placer.js`.
- [ ] **No city yet (Q7).** The nested-squares site on core/city is the core/city session's work (PLAN.md section 7); the kit stops at Q6.
- [ ] **The Xanadu kit's own pages are behind main's core** (found 2026-11-11, not this kit's doing): a rebuild of `settlements/xanadu`
  today changes `dist/xanadu.html` and `dist/erewhon.html` (core/shader's `06-core-khook.js` and core/water's fragments moved on main
  without a Xanadu rebuild). The `--kit` option leaves those pages byte-identical to what the old `build.py` makes from the same tree.

From the 2026-12-07 sweep (`SWEEP-2026-12-07.md`):

- [ ] **The modular house (QMOD, `src/89q6a`-`c`) needs core/modhouse, and the pages that take it did not list it** ("require is not
  defined" or `KMODHOUSE` undefined at load: `89q6a-qb-mod-record.js` falls back to `require()` when `KMODHOUSE` is absent). Lightwall,
  Azure Dream (east and west ends), Beacon, the Flashing Eye, Opal Ford and Viridian. Fixed in 759e55116 on
  `claude/monastery-asbuilt-fixes-8f96c0` (`core/modhouse/10-core-modhouse.js` in those six kit.json files; `settlements/qiblai`
  and `kits/qiblai` had it); `tools/reach.py kits/qiblai/src/89q6a-qb-mod-record.js` lists 8 builds, all 8 then carry it. Not on
  `main` yet. Owed: declare the need in `tools/fragment_needs.json` so `check_assembly` fails the build, not the page.
- [ ] **`tests/test-modular-draw.js` fails in layers on `main`**: (a) `kit_bundle.py` with `scrap=True` has included core/modhouse
  since 84c682890 and the test adds it again ("KMODHOUSE already declared"); (b) then `vnBody is not defined`; (c) then "Cannot read
  properties of undefined (reading 'push')" in 89q6c (731c09308, 9280ab8dd). The modular-kit work's to fix; grep other `tests/`
  for a second `10-core-modhouse` include.
- [x] **Fixed in 5f35b339e (2026-12-08, the integration round): the flower bed declares its own colour; 9280ab8dd had taken the shared `const c=xC(hex)` out with the stand-ins.** Grep 9280ab8dd's diff for other removed `const` lines whose names are still read below. Was: **`qnMedPlant`: "c is not defined"** (`src/89q3m`) breaks `qb_meditation_garden`, so the sheet's verify fails on the error
  panel. `tools/reach.py` says 89q3m reaches kits/ancients too: pages pass only while their layout never asks for that def. Its
  last editor's to fix (`git log` on it).
- [ ] **The block cutter (`src/89q5s`, `qnIxCut`) missed doors**: it cut only a block's first door, skipped meshes it had cut before
  (the Lip Range's houses share one InstancedMesh block) and `door.shut` closed every door. Fixed in 759e55116 (every planned door
  cut, `KDOORCUT.qiblai` counting planned, cut and uncut, `tests/test-cut.js` 40 checks), not on `main` yet.
- [ ] **A `bath` room is never furnished**: kits/interiors' `bath` programme needs a bathtub, toilet and washbasin, which no Qiblai
  or Xanadu catalog piece is. The Flashing Eye's Bath House had 0 pieces; `QB_BATHHOUSE` in 89q5f (46d1b40e8, the monastery
  branch) swaps in a pool or basin, racks, a stove, benches and lamps (9 pieces).
